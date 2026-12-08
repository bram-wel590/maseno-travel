create extension if not exists pgcrypto;

create table public.trips (
  id bigint generated always as identity primary key,
  operator_name text not null,
  origin text not null,
  destination text not null,
  departure_time text not null,
  arrival_time text not null,
  duration text not null,
  price_kes integer not null check (price_kes > 0),
  rating numeric(2, 1) not null default 0 check (rating between 0 and 5),
  bus_type text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  trip_id bigint not null references public.trips(id),
  travel_date date not null,
  seats text[] not null,
  phone_number text not null,
  reference text not null unique,
  amount_kes integer not null check (amount_kes > 0),
  status text not null default 'pending_payment'
    check (status in ('pending_payment', 'confirmed', 'payment_failed', 'payment_review')),
  checkout_request_id text unique,
  mpesa_receipt text,
  paid_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.booking_seats (
  id bigint generated always as identity primary key,
  booking_id uuid not null references public.bookings(id) on delete cascade,
  trip_id bigint not null references public.trips(id),
  travel_date date not null,
  seat_number text not null check (seat_number ~ '^[A-F][1-4]$'),
  expires_at timestamptz,
  unique (trip_id, travel_date, seat_number)
);

create index trips_active_route_departure_idx
  on public.trips (origin, destination, departure_time)
  where is_active;
create index bookings_user_created_at_idx
  on public.bookings (user_id, created_at desc);
create index booking_seats_trip_date_idx
  on public.booking_seats (trip_id, travel_date);
create unique index bookings_mpesa_receipt_key
  on public.bookings (mpesa_receipt)
  where mpesa_receipt is not null;

alter table public.trips enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_seats enable row level security;

create or replace function public.user_has_booking_for_trip(p_trip_id bigint)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.bookings b
    where b.trip_id = p_trip_id
      and b.user_id = auth.uid()
  );
$$;

revoke all on function public.user_has_booking_for_trip(bigint) from public;
grant execute on function public.user_has_booking_for_trip(bigint)
  to anon, authenticated;

create policy "Active trips are visible to everyone"
  on public.trips for select
  using (is_active or public.user_has_booking_for_trip(id));

create policy "Users can view their own bookings"
  on public.bookings for select
  to authenticated
  using (user_id = (select auth.uid()));

revoke all on public.trips, public.bookings, public.booking_seats
  from anon, authenticated;
grant select on public.trips to anon, authenticated;
grant select on public.bookings to authenticated;

create or replace function public.get_taken_seats(
  p_trip_id bigint,
  p_travel_date date
)
returns text[]
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  return coalesce(
    array(
      select bs.seat_number
      from public.booking_seats bs
      where bs.trip_id = p_trip_id
        and bs.travel_date = p_travel_date
        and (bs.expires_at is null or bs.expires_at > now())
      order by bs.seat_number
    ),
    '{}'::text[]
  );
end;
$$;

create or replace function public.create_pending_booking(
  p_trip_id bigint,
  p_travel_date date,
  p_seats text[],
  p_phone_number text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_trip public.trips%rowtype;
  v_booking_id uuid;
  v_reference text;
  v_seats text[];
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(v_user_id::text, 0));

  if exists (
    select 1
    from public.bookings b
    where b.user_id = v_user_id
      and b.status = 'pending_payment'
      and b.created_at > now() - interval '10 minutes'
  ) then
    raise exception 'A payment request is already in progress';
  end if;

  if p_travel_date < (now() at time zone 'Africa/Nairobi')::date then
    raise exception 'Travel date must be today or later';
  end if;

  if p_phone_number !~ '^254[17][0-9]{8}$' then
    raise exception 'Enter a valid Kenyan mobile number';
  end if;

  if p_seats is null
    or cardinality(p_seats) < 1
    or cardinality(p_seats) > 5
    or exists (
      select 1
      from unnest(p_seats) as requested(seat_number)
      where requested.seat_number !~ '^[A-F][1-4]$'
    )
    or cardinality(p_seats) <> (
      select count(distinct requested.seat_number)
      from unnest(p_seats) as requested(seat_number)
    )
  then
    raise exception 'Select between one and five unique valid seats';
  end if;

  select *
    into v_trip
    from public.trips
    where id = p_trip_id and is_active
    for share;

  if not found then
    raise exception 'Trip is unavailable';
  end if;

  if p_travel_date = (now() at time zone 'Africa/Nairobi')::date
    and v_trip.departure_time::time <=
      (now() at time zone 'Africa/Nairobi')::time
  then
    raise exception 'Departure time has already passed';
  end if;

  v_seats := array(select distinct unnest(p_seats) order by 1);
  delete from public.booking_seats
    where expires_at <= now();

  v_booking_id := gen_random_uuid();
  v_reference := 'MT' || upper(
    substr(replace(gen_random_uuid()::text, '-', ''), 1, 10)
  );

  insert into public.bookings (
    id,
    user_id,
    trip_id,
    travel_date,
    seats,
    phone_number,
    reference,
    amount_kes
  )
  values (
    v_booking_id,
    v_user_id,
    v_trip.id,
    p_travel_date,
    v_seats,
    p_phone_number,
    v_reference,
    v_trip.price_kes * cardinality(v_seats)
  );

  insert into public.booking_seats (
    booking_id,
    trip_id,
    travel_date,
    seat_number,
    expires_at
  )
  select
    v_booking_id,
    v_trip.id,
    p_travel_date,
    seat_number,
    now() + interval '10 minutes'
  from unnest(v_seats) as requested(seat_number);

  return jsonb_build_object(
    'id', v_booking_id,
    'reference', v_reference,
    'amount_kes', v_trip.price_kes * cardinality(v_seats)
  );
end;
$$;

revoke all on function public.get_taken_seats(bigint, date) from public, anon;
revoke all on function public.create_pending_booking(bigint, date, text[], text)
  from public, anon;
grant execute on function public.get_taken_seats(bigint, date) to authenticated;
grant execute on function public.create_pending_booking(bigint, date, text[], text)
  to authenticated;

insert into public.trips (
  operator_name,
  origin,
  destination,
  departure_time,
  arrival_time,
  duration,
  price_kes,
  rating,
  bus_type
)
values
  ('Maseno Express', 'Nairobi', 'Kisumu', '07:30', '15:00', '7h 30m', 1500, 4.8, 'Executive • AC'),
  ('Lake Region Shuttle', 'Nairobi', 'Kisumu', '09:00', '16:45', '7h 45m', 1250, 4.6, 'Standard • USB'),
  ('Coastline Coaches', 'Nairobi', 'Mombasa', '21:00', '06:30', '9h 30m', 2000, 4.7, 'Sleeper • AC'),
  ('Rift Valley Express', 'Nairobi', 'Eldoret', '08:15', '14:45', '6h 30m', 1300, 4.5, 'Executive • USB'),
  ('Western Link', 'Kisumu', 'Kakamega', '10:00', '12:00', '2h', 500, 4.4, 'Standard');

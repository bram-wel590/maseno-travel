alter table public.trips
  add column plate_number text;

update public.trips as trip
set operator_name = 'Maseno Coaches',
    plate_number = fleet.plate_number
from (
  values
    ('Nairobi', 'Kisumu', '07:30', 'KDK 123V'),
    ('Nairobi', 'Kisumu', '09:00', 'KCG 290M'),
    ('Nairobi', 'Mombasa', '21:00', 'KED 111N'),
    ('Nairobi', 'Eldoret', '08:15', 'KDZ 234K'),
    ('Kisumu', 'Kakamega', '10:00', 'KED 987L')
) as fleet(origin, destination, departure_time, plate_number)
where trip.origin = fleet.origin
  and trip.destination = fleet.destination
  and trip.departure_time = fleet.departure_time;

do $$
begin
  if exists (select 1 from public.trips where plate_number is null) then
    raise exception 'Every existing trip must be assigned a fleet plate before applying this migration';
  end if;
end;
$$;

insert into public.trips (
  operator_name,
  origin,
  destination,
  departure_time,
  arrival_time,
  duration,
  price_kes,
  rating,
  bus_type,
  plate_number
)
values
  ('Maseno Coaches', 'Nairobi', 'Nakuru', '06:45', '09:30', '2h 45m', 900, 4.6, 'Executive • AC', 'KEA 432S'),
  ('Maseno Coaches', 'Nairobi', 'Malindi', '20:00', '06:30', '10h 30m', 2300, 4.7, 'Sleeper • AC', 'KEG 327H'),
  ('Maseno Coaches', 'Nairobi', 'Maseno', '08:30', '16:00', '7h 30m', 1450, 4.7, 'Executive • AC', 'KAW 437X'),
  ('Maseno Coaches', 'Kisumu', 'Luanda', '09:30', '11:00', '1h 30m', 400, 4.5, 'Standard', 'KBC 878A'),
  ('Maseno Coaches', 'Mombasa', 'Voi', '07:00', '10:30', '3h 30m', 850, 4.5, 'Executive • USB', 'KDT 120D'),
  ('Maseno Coaches', 'Nairobi', 'Busia', '21:00', '06:00', '9h', 1800, 4.6, 'Sleeper • AC', 'KCD 238G');

alter table public.trips
  alter column plate_number set not null;

create unique index trips_plate_number_key
  on public.trips (plate_number);

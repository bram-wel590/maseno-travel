import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const jsonResponse = (status: number, body: Record<string, unknown>) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

const darajaBaseUrl = () =>
  Deno.env.get("MPESA_ENVIRONMENT") === "production"
    ? "https://api.safaricom.co.ke"
    : "https://sandbox.safaricom.co.ke";

const nairobiTimestamp = () => {
  const parts = new Intl.DateTimeFormat("en-GB", {
    timeZone: "Africa/Nairobi",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    hourCycle: "h23",
  }).formatToParts(new Date());
  const values = Object.fromEntries(
    parts.filter((part) => part.type !== "literal").map((part) => [
      part.type,
      part.value,
    ]),
  );
  return `${values.year}${values.month}${values.day}${values.hour}${values.minute}${values.second}`;
};

const markBookingFailed = async (serviceClient: ReturnType<typeof createClient>, bookingId: string) => {
  const { error } = await serviceClient
    .from("bookings")
    .update({ status: "payment_failed" })
    .eq("id", bookingId)
    .eq("status", "pending_payment");

  if (error) {
    console.error("Could not mark booking payment as failed", error.message);
    return;
  }

  const { error: seatError } = await serviceClient
    .from("booking_seats")
    .update({ expires_at: new Date().toISOString() })
    .eq("booking_id", bookingId);
  if (seatError) {
    console.error("Could not release failed payment seat reservation", seatError.message);
  }
};

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse(405, { error: "Method not allowed" });
  }

  const authorization = request.headers.get("Authorization");
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const publishableKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const darajaKey = Deno.env.get("MPESA_CONSUMER_KEY");
  const darajaSecret = Deno.env.get("MPESA_CONSUMER_SECRET");
  const shortcode = Deno.env.get("MPESA_SHORTCODE");
  const passkey = Deno.env.get("MPESA_PASSKEY");
  const callbackSecret = Deno.env.get("MPESA_CALLBACK_SECRET");
  const environment = Deno.env.get("MPESA_ENVIRONMENT");
  const transactionType = Deno.env.get("MPESA_TRANSACTION_TYPE") ??
    "CustomerPayBillOnline";

  if (
    !authorization || !supabaseUrl || !publishableKey || !serviceRoleKey ||
    !darajaKey || !darajaSecret || !shortcode || !passkey ||
    !callbackSecret || callbackSecret.length < 32 ||
    (environment !== "sandbox" && environment !== "production")
  ) {
    return jsonResponse(503, { error: "Payment service is not configured" });
  }
  if (
    transactionType !== "CustomerPayBillOnline" &&
    transactionType !== "CustomerBuyGoodsOnline"
  ) {
    return jsonResponse(503, { error: "M-Pesa transaction type is not configured" });
  }

  const userClient = createClient(supabaseUrl, publishableKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const serviceClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: userData, error: userError } = await userClient.auth.getUser();
  if (userError || !userData.user) {
    return jsonResponse(401, { error: "Sign in before starting checkout" });
  }

  let input: {
    trip_id?: number;
    travel_date?: string;
    seats?: string[];
    phone_number?: string;
  };
  try {
    input = await request.json();
  } catch {
    return jsonResponse(400, { error: "Request body must be valid JSON" });
  }

  if (
    !Number.isInteger(input.trip_id) ||
    typeof input.travel_date !== "string" ||
    !Array.isArray(input.seats) ||
    typeof input.phone_number !== "string"
  ) {
    return jsonResponse(400, { error: "Trip, date, seats, and phone number are required" });
  }

  const { data: booking, error: bookingError } = await userClient.rpc(
    "create_pending_booking",
    {
      p_trip_id: input.trip_id,
      p_travel_date: input.travel_date,
      p_seats: input.seats,
      p_phone_number: input.phone_number,
    },
  );
  if (bookingError || !booking) {
    return jsonResponse(400, {
      error: bookingError?.message ?? "Could not reserve the selected seats",
    });
  }

  try {
    const oauthResponse = await fetch(
      `${darajaBaseUrl()}/oauth/v1/generate?grant_type=client_credentials`,
      {
        headers: {
          Authorization: `Basic ${btoa(`${darajaKey}:${darajaSecret}`)}`,
        },
      },
    );
    const oauth = await oauthResponse.json();
    if (!oauthResponse.ok || typeof oauth.access_token !== "string") {
      throw new Error("Daraja authentication failed");
    }

    const timestamp = nairobiTimestamp();
    const password = btoa(`${shortcode}${passkey}${timestamp}`);
    const callbackUrl = new URL(
      `${supabaseUrl}/functions/v1/mpesa-callback`,
    );
    callbackUrl.searchParams.set("token", callbackSecret);
    callbackUrl.searchParams.set("booking_id", booking.id);
    const phoneNumber = input.phone_number;

    const stkResponse = await fetch(
      `${darajaBaseUrl()}/mpesa/stkpush/v1/processrequest`,
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${oauth.access_token}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          BusinessShortCode: shortcode,
          Password: password,
          Timestamp: timestamp,
          TransactionType: transactionType,
          Amount: booking.amount_kes,
          PartyA: phoneNumber,
          PartyB: shortcode,
          PhoneNumber: phoneNumber,
          CallBackURL: callbackUrl.toString(),
          AccountReference: booking.reference,
          TransactionDesc: "Bus ticket",
        }),
      },
    );
    const stk = await stkResponse.json();
    if (
      !stkResponse.ok ||
      stk.ResponseCode !== "0" ||
      typeof stk.CheckoutRequestID !== "string"
    ) {
      throw new Error(
        typeof stk.errorMessage === "string"
          ? stk.errorMessage
          : "Daraja did not accept the STK Push request",
      );
    }

    const { error: updateError } = await serviceClient
      .from("bookings")
      .update({ checkout_request_id: stk.CheckoutRequestID })
      .eq("id", booking.id)
      .eq("user_id", userData.user.id);
    if (updateError) {
      console.error(
        "M-Pesa accepted the request; callback will reconcile the checkout reference",
        updateError.message,
      );
    }

    return jsonResponse(200, {
      booking_id: booking.id,
      reference: booking.reference,
      amount_kes: booking.amount_kes,
      customer_message: stk.CustomerMessage ?? "Check your phone for the M-Pesa prompt",
    });
  } catch (error) {
    await markBookingFailed(serviceClient, booking.id);
    console.error("M-Pesa STK Push could not be started", error);
    return jsonResponse(502, {
      error: error instanceof Error ? error.message : "M-Pesa request failed",
    });
  }
});

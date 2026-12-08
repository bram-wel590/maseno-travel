import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const jsonResponse = (status: number, body: Record<string, unknown>) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

const tokenMatches = (actual: string, expected: string) => {
  const encoder = new TextEncoder();
  const actualBytes = encoder.encode(actual);
  const expectedBytes = encoder.encode(expected);
  if (actualBytes.length !== expectedBytes.length) return false;

  let difference = 0;
  for (let index = 0; index < actualBytes.length; index += 1) {
    difference |= actualBytes[index] ^ expectedBytes[index];
  }
  return difference === 0;
};

Deno.serve(async (request: Request) => {
  if (request.method !== "POST") {
    return jsonResponse(405, { error: "Method not allowed" });
  }

  const expectedToken = Deno.env.get("MPESA_CALLBACK_SECRET");
  const receivedToken = new URL(request.url).searchParams.get("token") ?? "";
  if (
    !expectedToken ||
    expectedToken.length < 32 ||
    !tokenMatches(receivedToken, expectedToken)
  ) {
    return jsonResponse(401, { error: "Invalid callback token" });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    return jsonResponse(503, { error: "Callback service is not configured" });
  }

  let callback: {
    Body?: {
      stkCallback?: {
        CheckoutRequestID?: string;
        ResultCode?: number;
        CallbackMetadata?: { Item?: Array<{ Name?: string; Value?: unknown }> };
      };
    };
  };
  try {
    callback = await request.json();
  } catch {
    return jsonResponse(400, { error: "Invalid callback JSON" });
  }

  const stk = callback.Body?.stkCallback;
  if (
    typeof stk?.CheckoutRequestID !== "string" ||
    typeof stk.ResultCode !== "number"
  ) {
    return jsonResponse(400, { error: "M-Pesa callback is missing required fields" });
  }

  const serviceClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const callbackUrl = new URL(request.url);
  const bookingId = callbackUrl.searchParams.get("booking_id");
  const bookingQuery = serviceClient
    .from("bookings")
    .select("id, amount_kes, phone_number, status, seats, checkout_request_id")
    .eq(
      bookingId ? "id" : "checkout_request_id",
      bookingId ?? stk.CheckoutRequestID,
    )
    .maybeSingle();
  const { data: booking, error: bookingError } = await bookingQuery;

  if (bookingError) {
    console.error("Could not locate booking for M-Pesa callback", bookingError.message);
    return jsonResponse(500, { error: "Could not process callback" });
  }
  if (!booking) {
    return jsonResponse(404, { error: "Unknown M-Pesa checkout request" });
  }
  if (
    booking.checkout_request_id &&
    booking.checkout_request_id !== stk.CheckoutRequestID
  ) {
    return jsonResponse(400, { error: "Checkout reference does not match booking" });
  }
  if (!booking.checkout_request_id) {
    const { error } = await serviceClient
      .from("bookings")
      .update({ checkout_request_id: stk.CheckoutRequestID })
      .eq("id", booking.id)
      .eq("status", "pending_payment");
    if (error) {
      console.error("Could not save callback checkout reference", error.message);
      return jsonResponse(500, { error: "Could not save checkout reference" });
    }
  }
  if (booking.status !== "pending_payment") {
    return jsonResponse(200, { ResultCode: 0, ResultDesc: "Callback already processed" });
  }

  if (stk.ResultCode !== 0) {
    const { error } = await serviceClient
      .from("bookings")
      .update({ status: "payment_failed" })
      .eq("id", booking.id)
      .eq("status", "pending_payment");
    if (error) {
      console.error("Could not save failed payment", error.message);
      return jsonResponse(500, { error: "Could not update booking" });
    }
    const { error: seatError } = await serviceClient
      .from("booking_seats")
      .update({ expires_at: new Date().toISOString() })
      .eq("booking_id", booking.id);
    if (seatError) {
      console.error("Could not release failed payment seat reservation", seatError.message);
      return jsonResponse(500, { error: "Could not release reserved seats" });
    }
    return jsonResponse(200, { ResultCode: 0, ResultDesc: "Payment failure recorded" });
  }

  const items = stk.CallbackMetadata?.Item ?? [];
  const metadata = new Map(items.map((item) => [item.Name, item.Value]));
  const amount = Number(metadata.get("Amount"));
  const phoneNumber = String(metadata.get("PhoneNumber") ?? "");
  const receipt = metadata.get("MpesaReceiptNumber");
  if (
    amount !== booking.amount_kes ||
    phoneNumber !== booking.phone_number ||
    typeof receipt !== "string" ||
    receipt.length === 0
  ) {
    console.error("M-Pesa callback does not match the reserved booking", booking.id);
    return jsonResponse(400, { error: "Payment details do not match booking" });
  }

  const { data: reservedSeats, error: seatError } = await serviceClient
    .from("booking_seats")
    .select("id")
    .eq("booking_id", booking.id)
    .or(`expires_at.is.null,expires_at.gt.${new Date().toISOString()}`);
  if (seatError) {
    console.error("Could not verify reserved seats", seatError.message);
    return jsonResponse(500, { error: "Could not verify seat reservation" });
  }

  const status = reservedSeats.length === booking.seats.length
    ? "confirmed"
    : "payment_review";

  if (status === "confirmed") {
    const { error } = await serviceClient
      .from("booking_seats")
      .update({ expires_at: null })
      .eq("booking_id", booking.id);
    if (error) {
      console.error("Could not finalize reserved seats", error.message);
      return jsonResponse(500, { error: "Could not finalize seat reservation" });
    }
  }

  const { error: updateError } = await serviceClient
    .from("bookings")
    .update({
      status,
      mpesa_receipt: receipt,
      paid_at: new Date().toISOString(),
    })
    .eq("id", booking.id)
    .eq("status", "pending_payment");
  if (updateError) {
    console.error("Could not confirm M-Pesa payment", updateError.message);
    return jsonResponse(500, { error: "Could not confirm payment" });
  }

  return jsonResponse(200, { ResultCode: 0, ResultDesc: status });
});

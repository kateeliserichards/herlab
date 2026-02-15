// Stripe Webhook Edge Function
// Handles: checkout.session.completed, customer.subscription.updated, customer.subscription.deleted

import Stripe from "https://esm.sh/stripe@14?target=denonext";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const stripe = new Stripe(Deno.env.get("STRIPE_API_KEY") as string, {
  apiVersion: "2024-11-20",
});
const cryptoProvider = Stripe.createSubtleCryptoProvider();

const supabase = createClient(
  Deno.env.get("SUPABASE_URL") ?? "",
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
);

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: corsHeaders() });
  }

  const signature = request.headers.get("Stripe-Signature");
  const body = await request.text();

  let event: Stripe.Event;
  try {
    event = await stripe.webhooks.constructEventAsync(
      body,
      signature ?? "",
      Deno.env.get("STRIPE_WEBHOOK_SIGNING_SECRET") ?? "",
      undefined,
      cryptoProvider
    );
  } catch (err) {
    console.error("Webhook signature verification failed:", err);
    return new Response(
      JSON.stringify({ error: (err as Error).message }),
      { status: 400, headers: corsHeaders() }
    );
  }

  try {
    switch (event.type) {
      case "checkout.session.completed": {
        const session = event.data.object as Stripe.Checkout.Session;
        const email = session.customer_email ?? session.customer_details?.email;
        const customerId =
          typeof session.customer === "string"
            ? session.customer
            : session.customer?.id;
        const subscriptionId =
          typeof session.subscription === "string"
            ? session.subscription
            : session.subscription?.id;

        if (!email) {
          console.error("checkout.session.completed: no customer email");
          return new Response(
            JSON.stringify({ error: "Missing customer email" }),
            { status: 400, headers: corsHeaders() }
          );
        }

        const { data: userId, error: rpcError } = await supabase.rpc(
          "get_user_id_by_email",
          { p_email: email }
        );

        if (rpcError || !userId) {
          console.error("get_user_id_by_email error:", rpcError, "email:", email);
          return new Response(
            JSON.stringify({ error: "User not found for email" }),
            { status: 400, headers: corsHeaders() }
          );
        }

        const plan =
          (session.metadata?.plan as string) ??
          (typeof session.subscription === "object" && session.subscription
            ? (session.subscription as Stripe.Subscription).items?.data?.[0]
                ?.price?.nickname ?? "pro"
            : "pro");

        const { error: insertError } = await supabase.from("subscriptions").upsert(
          {
            user_id: userId,
            stripe_customer_id: customerId ?? undefined,
            stripe_subscription_id: subscriptionId ?? undefined,
            status: "active",
            plan,
            current_period_end: null, // will be set on subscription.updated
            updated_at: new Date().toISOString(),
          },
          { onConflict: "user_id" }
        );

        if (insertError) {
          console.error("subscriptions insert error:", insertError);
          return new Response(
            JSON.stringify({ error: insertError.message }),
            { status: 500, headers: corsHeaders() }
          );
        }

        console.log("checkout.session.completed: subscription created for", email);
        break;
      }

      case "customer.subscription.updated": {
        const sub = event.data.object as Stripe.Subscription;
        const plan =
          sub.items?.data?.[0]?.price?.nickname ?? sub.metadata?.plan ?? "pro";

        const { error } = await supabase
          .from("subscriptions")
          .update({
            status: sub.status,
            plan,
            current_period_end: sub.current_period_end
              ? new Date(sub.current_period_end * 1000).toISOString()
              : null,
            updated_at: new Date().toISOString(),
          })
          .eq("stripe_subscription_id", sub.id);

        if (error) {
          console.error("customer.subscription.updated error:", error);
          return new Response(
            JSON.stringify({ error: error.message }),
            { status: 500, headers: corsHeaders() }
          );
        }

        console.log("customer.subscription.updated:", sub.id);
        break;
      }

      case "customer.subscription.deleted": {
        const sub = event.data.object as Stripe.Subscription;

        const { error } = await supabase
          .from("subscriptions")
          .update({
            status: "cancelled",
            updated_at: new Date().toISOString(),
          })
          .eq("stripe_subscription_id", sub.id);

        if (error) {
          console.error("customer.subscription.deleted error:", error);
          return new Response(
            JSON.stringify({ error: error.message }),
            { status: 500, headers: corsHeaders() }
          );
        }

        console.log("customer.subscription.deleted:", sub.id);
        break;
      }

      default:
        console.log(`Unhandled event type: ${event.type}`);
    }

    return new Response(JSON.stringify({ received: true }), {
      status: 200,
      headers: { ...corsHeaders(), "Content-Type": "application/json" },
    });
  } catch (err) {
    console.error("Webhook handler error:", err);
    return new Response(
      JSON.stringify({ error: (err as Error).message }),
      { status: 500, headers: corsHeaders() }
    );
  }
});

function corsHeaders(): Record<string, string> {
  return {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, Stripe-Signature",
  };
}

-- Helper for stripe-webhook: lookup user_id by email (from Stripe Checkout)
-- Used server-side only; SECURITY DEFINER allows reading auth.users
CREATE OR REPLACE FUNCTION public.get_user_id_by_email(p_email text)
RETURNS uuid
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT id FROM auth.users WHERE email = p_email LIMIT 1;
$$;

-- Index for webhook lookups by stripe_subscription_id
CREATE INDEX IF NOT EXISTS idx_subscriptions_stripe_sub_id ON subscriptions(stripe_subscription_id);

# Supabase Migration Setup

## Google Sign-In (OAuth)

The "Sign in to continue to ivdinkmrqnhtbwfabbjr.supabase.co" text on the Google page is normal — Supabase handles auth securely. Users return to HerLab after signing in.

**Configure Supabase for your production URL:**

1. Go to [Supabase Dashboard](https://supabase.com/dashboard) → Your Project → **Authentication** → **URL Configuration**
2. Set **Site URL** to `https://herlab.app` (or your production domain)
3. Under **Redirect URLs**, add:
   - `https://herlab.app`
   - `https://herlab.app/`
   - `http://localhost:3000` (for local dev only)

**Configure Google Cloud Console:**

1. Go to [Google Cloud Console](https://console.cloud.google.com) → APIs & Services → Credentials
2. Edit your OAuth 2.0 Client ID
3. Add **Authorized JavaScript origins**: `https://herlab.app`
4. Add **Authorized redirect URIs**: `https://ivdinkmrqnhtbwfabbjr.supabase.co/auth/v1/callback` (Supabase provides this in Authentication → Providers → Google)
5. In OAuth consent screen, set **App name** to "HerLab" for a clearer user experience

---

## Run the Migration

1. Go to your [Supabase Dashboard](https://supabase.com/dashboard) → Your Project → SQL Editor
2. Open `supabase/migrations/20250215000000_create_herlab_tables.sql`
3. Copy the entire contents and paste into the SQL Editor
4. Click **Run** to execute

This creates all tables with:
- `user_id` column (UUID, references `auth.users`)
- Row Level Security (RLS) so users can only read/write their own data

## Tables Created

| Table | Description |
|-------|-------------|
| profiles | User profile, water/sleep goals, theme, onboarded flags |
| weights | Weight log entries |
| period_days | Period calendar dates |
| cycle_settings | Cycle length, period length |
| symptom_log | Symptom entries |
| photos | Progress photos (base64) |
| journal_entries | Journal entries with mood |
| blood_results | Blood work results |
| care_team | Healthcare providers |
| water_log | Daily water intake (date → ml) |
| sleep_log | Sleep entries |
| fitness_answers | Fitness quiz answers (JSONB) |
| measurements | Body measurements |
| receipts | Medical expense receipts |
| reminders | Reminder settings (JSONB) |
| events | Important events (wedding, vacation, etc.) |
| personal_bests | Personal best records |
| medications | Medication list |
| diagnoses | Health diagnoses |
| herbal_data | Herbal pet/gamification data (JSONB) |

## Data Flow

- **On login**: All user data is loaded from Supabase into the app
- **On save**: Data is written to Supabase and cached in localStorage
- **Offline**: localStorage acts as a fallback cache; data syncs when back online
- **Anonymous**: Without auth, the app uses localStorage only (no Supabase)

## Stripe Webhook (subscriptions)

A Supabase Edge Function `stripe-webhook` handles Stripe events for subscriptions.

### 1. Run the migration

Run `supabase/migrations/20250215000002_webhook_get_user_by_email.sql` in the SQL Editor (creates `get_user_id_by_email` helper).

### 2. Set environment variables

In [Supabase Dashboard](https://supabase.com/dashboard) → Project → **Edge Functions** → **Secrets**, add:

| Secret | Description |
|--------|-------------|
| `STRIPE_WEBHOOK_SIGNING_SECRET` | From Stripe Dashboard → Webhooks → your endpoint → **Signing secret** (`whsec_...`) |
| `STRIPE_API_KEY` | Stripe secret key (`sk_live_...` or `sk_test_...`) |

### 3. Deploy the function

```bash
supabase functions deploy stripe-webhook --no-verify-jwt
```

### 4. Configure Stripe webhook

In [Stripe Dashboard](https://dashboard.stripe.com) → **Developers** → **Webhooks** → **Add endpoint**:

- **Endpoint URL**: `https://ivdinkmrqnhtbwfabbjr.supabase.co/functions/v1/stripe-webhook`
- **Events**: `checkout.session.completed`, `customer.subscription.updated`, `customer.subscription.deleted`

Copy the **Signing secret** and add it as `STRIPE_WEBHOOK_SIGNING_SECRET` in Supabase.

## Generate PB Events (AI)

A Supabase Edge Function `generate-pb-events` uses Claude to generate a list of personal-best events for any sport the user enters (e.g. swimming, powerlifting, triathlon).

### 1. Set environment variable

In **Edge Functions** → **Secrets**, add:

| Secret | Description |
|--------|-------------|
| `ANTHROPIC_API_KEY` | Your Anthropic API key from [console.anthropic.com](https://console.anthropic.com) |

### 2. Deploy the function

```bash
supabase functions deploy generate-pb-events
```

If not deployed, the app falls back to predefined events for common sports (swimming, running, powerlifting, triathlon, cycling, strength).

# SPIDER MARKET backend starter

## What this adds
- Supabase email/password authentication for seller accounts.
- Seller profile records.
- Product records stored in PostgreSQL.
- Row Level Security: sellers can manage only their own products.
- Public visitors can read products only after they are active.

## Setup
1. Create a Supabase project: https://supabase.com/dashboard
2. Open SQL Editor and run `schema.sql`.
3. Open Project Settings → API and copy the Project URL and anon/public key.
4. Copy `config.example.js` to `../config.js` (path: `market/config.js`) and fill in those public values.
5. In Supabase Authentication → URL Configuration, add the deployed seller page URL to allowed redirect URLs:
   `https://keribondar-lgtm.github.io/spider-global/market/seller.html`
6. Configure email confirmation and SMTP before inviting real sellers.

## Security
- Never place a service_role or secret key in the frontend or Git.
- Product records are created as drafts. The schema intentionally does not let sellers publish directly; add a reviewed moderation workflow before public listing.
- No checkout, payments, payouts, tax, shipping, refunds or buyer order processing is implemented.
- GitHub Pages is a static frontend. Supabase is the separate backend service.

## Current status
The seller page can connect after configuration. Until a real Supabase project is configured, authentication and database operations are unavailable. Do not treat this as a live marketplace.

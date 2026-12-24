# Full ServiceNear setup

The project now includes a shared worker account flow, owned service listings, subscription checks, Stripe Checkout, a billing portal, and webhook handling. It also keeps a browser-only demo mode when Supabase is not configured.

## 1. Supabase database and accounts

1. Create a Supabase project.
2. Run `supabase/schema.sql` in the Supabase SQL Editor. It creates the provider, subscription, and customer review tables and their access rules. If Supabase was configured earlier, run `supabase/add-job-categories.sql` to allow the expanded job families. The full schema also includes this category update for new setups.
3. In Supabase Authentication settings, enable email/password sign-in and set the Site URL to `http://localhost:3000/workers.html` for local development.
4. Copy the Project URL and `anon` public key into `config.js`.

## 2. Stripe recurring plans

1. In Stripe, create monthly recurring prices that match the displayed Starter ($4.99/month) and Growth ($9.99/month) plans.
2. Copy each Stripe Price ID.
3. Copy `.env.example` to `.env`. Add the Supabase URL, anon key, service role key, Stripe test secret key, the two Price IDs, and a webhook signing secret.
4. Keep `.env` private. The Stripe secret key and Supabase service role key belong only on the server; never put them in `config.js` or publish them.
5. For local webhook testing, use Stripe CLI to forward events to `http://localhost:3000/api/stripe-webhook`. Handle `checkout.session.completed`, `customer.subscription.created`, `customer.subscription.updated`, `customer.subscription.deleted`, and `invoice.payment_failed`.

## 3. Run the site

Use Node.js 20 or newer. In a terminal opened in this folder, run `npm start`, then visit `http://localhost:3000`. The server has no package dependencies to install.

Workers can create accounts, choose a recurring plan, publish multiple services, and edit or remove their own services. Starter allows up to three services; Growth allows unlimited services. A successful Stripe webhook activates the subscription in Supabase. The worker page also has a Manage billing button for the Stripe customer portal.

Professionals set an exact service pin by clicking the map or explicitly allowing device location; the coordinates are stored with their listing and shown publicly. Visitors can explicitly share their current location to center the map and see mapped services within 50 km, with real distances. Visitor coordinates stay in the browser and are not saved. Browser location requires HTTPS or localhost. The map uses Leaflet with OpenStreetMap tiles and visible attribution; follow the OpenStreetMap tile usage policy. Older listings without coordinates do not appear as map pins until their owner edits them and chooses a location. Use Stripe test credentials for development; live billing is only enabled after the project values, Stripe prices, webhook, and HTTPS hosting are configured.

Customers can post a 1–5 star rating and a written review from each service card. On the local demo server, reviews are saved in `data/reviews.json`, so they persist across reloads and browsers using that server. With Supabase configured, reviews are instead stored in `provider_reviews`, and the provider's average and rating count update automatically. Reviews are public and currently do not require a customer account.

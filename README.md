# ServiceNear

ServiceNear is a web app for finding local professionals and managing service listings. It includes a map-based search experience, reviews, worker accounts, optional subscriptions, and a support chat that can run through Ollama on your computer.

## What it includes

- Browse and filter service listings by category, rating, and distance.
- View mapped services and choose to share your location with the page for nearby results. Visitor location is used in the browser and is not saved.
- Create and manage worker accounts and service listings when Supabase is configured.
- Add and read service reviews. Local demo reviews are stored in `data/reviews.json`; Supabase-backed reviews use the database setup described below.
- Optional Stripe Checkout and billing portal support for the Starter and Growth plans.
- Optional local support chat using Ollama and the `qwen3:8b` model.

## Run locally

### Requirements

- Node.js 20 or newer
- Optional: [Ollama](https://ollama.com/) with the `qwen3:8b` model for the support chat

The server uses Node.js built-in modules, so no `npm install` step is needed.

1. Open a terminal in this folder.
2. Start the app:

   ```bash
   npm start
   ```

3. Open [http://localhost:3000](http://localhost:3000).

To use the local support chat, install Ollama and run:

```bash
ollama run qwen3:8b
```

The server defaults to `http://127.0.0.1:11434` and `qwen3:8b`. You can override these with `OLLAMA_URL` and `OLLAMA_MODEL` in a local `.env` file. Do not commit `.env` or put secret keys in browser-side files.

## Optional Supabase and Stripe setup

The app can run as a local demo without account or billing credentials. To configure shared worker accounts, saved listings and reviews, or Stripe subscriptions, follow [DATABASE_SETUP.md](DATABASE_SETUP.md). It covers the Supabase schema, browser-safe public settings, server-only secrets, Stripe prices, and webhook setup.

Copy `.env.example` to `.env` for local server settings. Keep the Supabase service-role key, Stripe secret key, and webhook secret private. `config.js` is browser-visible, so only place the Supabase public URL and anon key there.

## Project files

- `index.html` - service search, map, and visitor interface
- `workers.html` - worker account and listing interface
- `server.js` - local Node.js server, support chat, reviews, and optional billing routes
- `jobs.js` - service categories and category icons
- `config.js` - browser-side Supabase settings
- `supabase/` - database schema and update scripts
- `data/reviews.json` - reviews saved by the local demo server
- `DATABASE_SETUP.md` - optional database and billing configuration

## Copyright

Copyright (c) 2026 AWS MICHLAOUI and ADEM FADHLEOUI.

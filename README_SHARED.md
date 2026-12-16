# Europe Winter Escape — Shared Link Edition

## What it does
- Create a shared trip and generate a long, unguessable link.
- Anyone holding the complete link can read/write shared expenses, booking notes, and checklist states.
- Shared data is polled every 8 seconds, not instant push notifications.
- The itinerary content is bundled in this version. This first shared prototype does not yet provide a collaborative editor for every itinerary event.

## One-time setup
1. Create a Supabase project at https://supabase.com/.
2. In Supabase Dashboard -> SQL Editor, run all of `supabase_setup.sql`.
3. Open Project Settings -> API. Copy the Project URL and public anon/publishable key.
4. Host this folder over HTTPS (e.g. GitHub Pages).
5. Open the hosted app, select Shared, paste the Project URL and public key, and connect.
6. Select Create new shared link and send that URL to family.
7. Family members open the same hosted app URL, enter the Supabase URL/key on their device, and paste the shared link to join.

## Security
Anyone with the full shared URL can read and change the trip data. Do not publish it publicly. Do not store passport numbers, card details, booking passwords, or sensitive personal information. Never put a Supabase service_role key in browser code; use only the public anon/publishable key.

## Limitations
- Sync polls every 8 seconds.
- Shared data includes expenses, order-note fields and checklist states. It does not yet sync edits to every itinerary event.
- Last-write-wins; simultaneous edits may overwrite each other.
- Offline edits are not queued.
- This package does not create a Supabase project, host the app, or generate a live shared URL automatically.

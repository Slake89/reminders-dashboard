# Reminders Dashboard — Setup Guide

A luxury reminders dashboard with push notifications to your phone. Same
stack as the Bills Tracker: Supabase + ntfy.sh + GitHub Actions + Netlify.

## What you get

- Beautiful light-theme dashboard (works on phone & desktop, installable as PWA)
- Create reminders with due date, time, priority, category, and repeat options
- Automatic push notifications every hour when reminders are due/overdue
- Cloud sync across all devices (Supabase)
- Offline support with auto-sync when back online
- Export/import backups

---

## Step 1 — Create a Supabase project

1. Go to [supabase.com](https://supabase.com) → **New Project**.
2. Pick a name (e.g. "reminders"), set a strong DB password, choose a region close to you.
3. Wait ~2 min for provisioning.
4. Go to **SQL Editor** → **New query** → paste the contents of
   `supabase/schema.sql` → **Run**. This creates the `reminders` table with
   Row Level Security and realtime enabled.
5. Go to **Settings → API** and copy:
   - **Project URL** (e.g. `https://xxxxx.supabase.co`)
   - **anon public** key

## Step 2 — Connect the dashboard

1. Open `index.html` and find the `CONFIG` section near the bottom of the file.
2. Replace the two placeholder values:
   ```js
   const SUPABASE_URL = 'https://YOUR-PROJECT.supabase.co';
   const SUPABASE_ANON_KEY = 'YOUR-ANON-KEY';
   ```
   with your actual Supabase URL and anon key.

The anon key is safe to ship publicly because Row Level Security is enabled.

### What happens to local reminders

Before Supabase is configured, reminders are stored in the browser's
`localStorage`. On the **first load after Supabase is configured**, each
device automatically merges its local reminders into the cloud — by `id`,
so multiple devices combine instead of overwriting. You'll see a "Merged N
local reminders into cloud" toast when it runs.

This merge runs **once per device**. As a backup, hit **Export** (top-right)
to save `reminders-backup.json` before setting up Supabase.

## Step 3 — Get push notifications on your phone

The reminder job runs **every hour** and sends a free push notification via
**ntfy.sh** — no app-store app, no account.

1. Install the **ntfy** app:
   [iOS](https://apps.apple.com/us/app/ntfy/id1625396347) /
   [Android](https://play.google.com/store/apps/details?id=io.heckel.ntfy).
2. In the app, tap **+** → **Subscribe to topic** → enter a topic name
   (generate a random one — treat it like a lightweight secret).
3. Add that topic name as a **GitHub repo secret** called `NTFY_TOPIC`.

### Add GitHub secrets

Go to your GitHub repo → **Settings** → **Secrets and variables** →
**Actions** → **New repository secret**. Add:

- `SUPABASE_URL` → your Supabase Project URL
- `SUPABASE_ANON_KEY` → your Supabase anon public key
- `NTFY_TOPIC` → the ntfy topic name you chose

To test immediately: **Actions** tab → **Reminder Check** → **Run workflow**.

### How notifications work

- **Overdue** reminders → sent with **urgent** priority (bypasses Do Not Disturb on most phones)
- **Due today** → sent with **high** priority
- **Coming up (1-3 days)** → sent with **default** priority
- If a reminder has a **time** set, it only notifies during that specific hour
- No notification is sent when there's nothing due

Since anyone who knows the topic name can subscribe, treat it like a
lightweight secret (a random string, not something guessable).

## Step 4 — Deploy

### Option A: Netlify (recommended)

1. Push this folder to a GitHub repo.
2. Go to [netlify.com](https://netlify.com) → **Add new site** → **Import from Git**.
3. Select your repo — no build command needed (it's a static site).
4. Deploy. You'll get a URL like `https://reminders-xxxx.netlify.app`.

### Option B: Any static host

Upload the folder to any static host (Vercel, Cloudflare Pages, GitHub Pages, etc.).
The only file that matters is `index.html` (plus `manifest.json` and
`service-worker.js` for PWA features).

---

## Features

| Feature | Details |
|---------|---------|
| Reminders | Title, notes, due date, optional time, category, priority, repeat |
| Categories | Personal, Work, Health, Errands, Home, Social, Finance, Other |
| Priority | High / Medium / Low (color-coded) |
| Repeat | None, Daily, Weekly, Monthly, Yearly (auto-creates next occurrence on complete) |
| Filters | All, Today, Overdue, Upcoming, Completed + search |
| Sync | Supabase cloud with localStorage offline fallback + realtime updates |
| Notifications | ntfy.sh push every hour (urgent for overdue, time-aware for timed reminders) |
| PWA | Installable on phone/desktop, works offline |
| Export/Import | JSON backup/restore |
| Theme | Light (luxury) default + dark mode toggle |

## Keyboard shortcuts

- `n` — New reminder
- `Esc` — Close modal

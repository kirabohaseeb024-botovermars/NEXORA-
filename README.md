# NEXORA — launch project

NEXORA is an advertisement-free opportunity and life-organisation platform. The first market is Uganda, with an architecture intended to scale internationally.

## What is included

- `index.html` — responsive dark-mode website prototype with opportunity search/filtering, saved items, a demo account panel, dashboard and Life Assist reminders.
- `backend/supabase/migrations/001_initial_schema.sql` — PostgreSQL schema and row-level security policies for profiles, opportunities, saved opportunities and reminders.
- `backend/src/nexora-api.js` — Supabase Auth and data-access functions.
- `backend/.env.example` — frontend-safe Supabase configuration placeholders.

## Important status

This is a runnable front-end prototype plus a backend integration foundation. It is **not yet a live production website**. The demo account uses browser local storage; it does not authenticate users securely, send email, sync across devices or deliver reminder notifications. The opportunity cards are illustrative samples, not verified live opportunities. Do not treat them as real offers or apply through them.

## Preview the website

Open `index.html` in a modern browser. For a local development server, from this folder run:

```bash
npm install --prefix backend
npm run dev --prefix backend
```

The commands above prepare the backend dependencies; the static prototype itself can be previewed directly. For a full Vite integration, the Supabase client still needs to be connected to the account, saved-item and reminder UI as described below.

## Connect a real Supabase backend

1. Create a Supabase project with help from a parent/guardian if account, billing or service terms require an adult.
2. In Supabase SQL Editor, run `backend/supabase/migrations/001_initial_schema.sql`.
3. Copy `backend/.env.example` to `backend/.env.local` and set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` using the project's public browser key.
4. Never place a Supabase `service_role` or secret key in browser code, this repository, screenshots or public hosting.
5. Connect `backend/src/nexora-api.js` to the UI and replace the demo account/local-storage handlers with `signUp`, `signIn`, `signOut`, `getMyProfile`, `listMySavedOpportunities`, `listMyReminders`, and the corresponding write functions.
6. Test registration, email confirmation, password reset and sign-out. Test the row-level security rules with two separate accounts.

## Before public launch

- Implement a protected administrator role and secure publishing workflow; never rely on a hidden browser button for admin security.
- Populate the directory only with opportunities verified against their original provider pages. Record source URL, country, eligibility, deadline and the date checked. Remove expired listings.
- Build and test reminder notifications; browser-local reminders alone are not dependable for critical deadlines.
- Complete business resources, information publishing and professional-connection workflows, including moderation and abuse reporting.
- Add a privacy notice, terms, contact/support channel, data deletion process and clear source/correction policy.
- Configure HTTPS, a domain, backups, monitoring, rate limits and production email delivery.
- Review privacy, consumer protection, business, tax and payment requirements with a qualified adult/professional before collecting money or personal data.

## Product principles

- No advertising placements or sale of personal data.
- Clear labels for sponsored/partner material if any are ever introduced; the current product plan is advertisement-free.
- Reliable information with visible sources and checked dates.
- User data private by default and protected by row-level security.
- No promise that an opportunity is guaranteed; users must verify eligibility and final terms with the provider.

# TradeLog

A private-first trading journal for Delta Exchange crypto futures and options.

**Live site:** https://tradelog-ayu56666.vercel.app  
**Stack:** Next.js 16.5.0 · React 19.2 · TypeScript · Tailwind CSS · Supabase

## Included in this first deployed build

- Email/password sign-up and sign-in through Supabase Auth
- Responsive dark trading-journal workspace
- Calendar view with monthly realized P&L and daily trade counts
- Manual trade entry for futures, options and spot
- Configurable P&L models: linear, inverse, options-premium, and manual fallback
- Account and trading-book creation
- Trade history search and CSV export
- Aggregate performance summaries
- PostgreSQL tables protected by user-scoped Row Level Security
- Private `trade-screenshots` storage bucket with user-folder policies

## Supabase setup

1. Copy `.env.example` to `.env.local`.
2. Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`.
3. Apply the SQL files in `supabase/migrations` in order.
4. In Supabase Authentication → URL Configuration, set the Site URL to the deployed URL and add it to the allowed redirect URLs.
5. Enable email/password sign-in.

Never put a Supabase service-role key in browser code or any `NEXT_PUBLIC_*` variable.

## Local development

```bash
npm install
npm run dev
```

## Important limitations in this first build

This is the first live foundation, not yet the complete feature list in the project brief. Trade editing/deletion, detailed psychology capture and analysis, screenshot upload UI, full analytics and equity charts, CSV import/column mapping, settings forms, and end-to-end security testing remain to be implemented. The options premium calculation uses the configured multiplier and must be checked against each instrument's contract specification before relying on it. Unconfigured contracts should use manual P&L.

The current deployment was created directly from source files. GitHub automatic deployments are not connected yet; link the repository to Vercel after adding a GitHub Login Connection in Vercel.

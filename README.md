# FUNDILINK 10.0 — Global Local Services Marketplace

## Included modules
1. Customer marketplace and service discovery
2. Fundi profiles and professional discovery
3. Job posting and local demo job management
4. Quotations and comparison/acceptance flow
5. Booking creation after quote acceptance
6. Hybrid payment choice and local payment records (simulated)
7. Supplier marketplace listings
8. Reviews/reputation foundation (database schema)
9. Admin workspace overview and demo status management
10. Multi-country-ready database fields and English/Kiswahili dashboard selector

## Honest implementation status
This is a feature-rich **front-end prototype** with local browser persistence. Demo records are stored in localStorage on the device/browser and are not synced between users. Seed professionals and suppliers are illustrative, not real verified listings. No real login, GPS, live chat, push notifications, identity verification, live payment, escrow, dispute case handling, AI matching or production admin security is active.

Do not enter sensitive personal information, identity documents, bank details or real payment credentials. Do not treat demo verification badges or sample profiles as proof of identity.

## Run locally
Install Node.js LTS, extract the archive, then:
```bash
npm install
npm run dev
```
Open the local Vite address displayed in the terminal.

Build:
```bash
npm run build
```

## Android packaging
After `npm run build`:
```bash
npx cap add android
npx cap sync android
npx cap open android
```
Build the APK from Android Studio. Android Studio and Android SDK are required.

## Backend next steps
1. Create a Supabase project.
2. Review `database/schema.sql` and apply it in a development project.
3. Enable Row Level Security and implement/test policies before connecting a client.
4. Add Supabase Auth, profile onboarding, storage upload and server-side functions.
5. Integrate a licensed payment provider for Tanzania; verify callbacks/webhooks on the server.
6. Add location permission and map/geospatial search with user consent.
7. Add notification, messaging, moderation and dispute workflows.

## Version 10.0 release note
The product direction is global-ready with Tanzania as initial launch market. Country, language and currency are data fields; actual country-specific payment, legal and verification integrations must be implemented before expansion.

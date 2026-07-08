# FirstStep

"Learn. Grow. Shine." — marketplace app connecting parents in Jakarta with
verified teachers for home classes/activities for kids aged 3-6 (swimming,
English, art, music, ballet, sports, montessori, gym, development, therapy).

Target user for store listing/content rating purposes: the parent (adult),
not the child.

## Design system

Reference mockup: `design/reference.png` — always match this mockup's feel
(layout, spacing, card style, bottom nav) rather than inventing new patterns.
Colors below were sampled directly from that mockup's color palette swatch,
so they are exact, not approximations.

- Primary green: `#5A9A7F`
- Secondary mint: `#ABD1C2`
- Accent coral: `#F7A695`
- Peach: `#F6E3D4`
- Background / cream: `#F4F0ED`
- Charcoal (text): `#4C4847`
- Secondary text: `#8A8583`
- Border: `#E3DEDA`
- Font: Google Fonts "Poppins" (clean, rounded, friendly)
- Corner radius: 16-20 on cards, fully pill-shaped (28) on buttons
- Shadows: none/very soft — rely on color contrast and thin borders instead
- Card-centric layout, generous whitespace, soft rounded icons

Defined in `lib/theme/app_colors.dart` and `lib/theme/app_theme.dart` —
extend those rather than hardcoding colors/styles in screens.

## Screens (build order)

1. Bottom tab shell (Home / Explore / Bookings / Messages / Profile)
2. Home — greeting, category grid, recommended teachers
3. Explore + filters (age / location / when)
4. Teacher profile — bio, reviews, book trial / chat
5. Booking flow — date/time picker → confirm
6. My bookings — upcoming/past, reschedule
7. Messages — list + conversation
8. Child profile — add/manage children
9. Login/signup — Google + email/password (email fully wired to Supabase
   Auth; Google sign-in pending OAuth client setup)

Build screens with placeholder/fake data first; wire to Supabase afterward.

## Tech stack

- Flutter (frontend, targeting Android first, iOS later via Codemagic cloud
  build since this is a Windows dev machine)
- Supabase (auth, Postgres DB, realtime chat) — connected; see
  `supabase/schema.sql` and `supabase/seed.sql`
- Tables: profiles, children, child_classes, teachers, categories,
  availability, bookings, reviews, conversations, messages

**Payments are intentionally deferred** — v1 ships with booking only; payment
happens in person/bank transfer. Don't add a payment integration unless
explicitly asked.

## Working conventions

- Commit to git after each screen/feature is working and confirmed.
- One screen per session; iterate against `design/reference.png` with
  screenshot feedback rather than trying to get it perfect in one shot.

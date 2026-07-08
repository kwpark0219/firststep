-- LittleSteps initial schema.
-- Paste into Supabase Dashboard -> SQL Editor -> Run.
-- Safe to re-run: guards with "if not exists" / "or replace" where possible,
-- but tables will error if they already exist (drop them first if iterating).

-- ─────────────────────────────────────────────────────────────────────────
-- Profiles (one row per parent, mirrors auth.users)
-- ─────────────────────────────────────────────────────────────────────────
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null,
  email text,
  created_at timestamptz not null default now()
);

-- Auto-create a profile row whenever someone signs up (Google or email).
create function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.email),
    new.email
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ─────────────────────────────────────────────────────────────────────────
-- Categories (Swimming, English, Art, ... — public reference data)
-- ─────────────────────────────────────────────────────────────────────────
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  icon_name text not null,
  sort_order int not null default 0
);

-- ─────────────────────────────────────────────────────────────────────────
-- Teachers (public listings)
-- ─────────────────────────────────────────────────────────────────────────
create table public.teachers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  initials text not null,
  subject text not null,
  category_id uuid references public.categories (id),
  location_type text not null check (location_type in ('home_visit', 'studio', 'online')),
  distance_label text,
  price_per_session int not null,
  rating numeric(2, 1) not null default 0,
  review_count int not null default 0,
  age_range text,
  bio text,
  verified boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.teachers (id) on delete cascade,
  reviewer_name text not null,
  rating numeric(2, 1) not null,
  comment text not null,
  created_at timestamptz not null default now()
);

create table public.availability (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.teachers (id) on delete cascade,
  day_of_week int not null check (day_of_week between 0 and 6),
  start_time time not null,
  end_time time not null
);

-- ─────────────────────────────────────────────────────────────────────────
-- Children (owned by a parent)
-- ─────────────────────────────────────────────────────────────────────────
create table public.children (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  initials text not null,
  birth_year int not null,
  traits text[] not null default '{}',
  interests text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table public.child_classes (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children (id) on delete cascade,
  subject text not null,
  schedule text not null
);

-- ─────────────────────────────────────────────────────────────────────────
-- Bookings
-- ─────────────────────────────────────────────────────────────────────────
create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid not null references public.profiles (id) on delete cascade,
  child_id uuid references public.children (id) on delete set null,
  teacher_id uuid not null references public.teachers (id) on delete cascade,
  class_date date not null,
  class_time text not null,
  duration_minutes int not null default 60,
  status text not null check (status in ('confirmed', 'pending', 'completed', 'cancelled')) default 'pending',
  created_at timestamptz not null default now()
);

-- ─────────────────────────────────────────────────────────────────────────
-- Messages
-- ─────────────────────────────────────────────────────────────────────────
create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid not null references public.profiles (id) on delete cascade,
  other_party_name text not null,
  other_party_initials text not null,
  created_at timestamptz not null default now()
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  is_me boolean not null,
  body text not null,
  created_at timestamptz not null default now()
);

-- ─────────────────────────────────────────────────────────────────────────
-- Row Level Security
-- ─────────────────────────────────────────────────────────────────────────
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.teachers enable row level security;
alter table public.reviews enable row level security;
alter table public.availability enable row level security;
alter table public.children enable row level security;
alter table public.child_classes enable row level security;
alter table public.bookings enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;

-- Public reference/listing data: anyone (including signed-out users) can read.
create policy "Categories are viewable by everyone" on public.categories for select using (true);
create policy "Teachers are viewable by everyone" on public.teachers for select using (true);
create policy "Reviews are viewable by everyone" on public.reviews for select using (true);
create policy "Availability is viewable by everyone" on public.availability for select using (true);

-- Profiles: a user can only see/edit their own row.
create policy "Users can view own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users can update own profile" on public.profiles for update using (auth.uid() = id);

-- Children: owned by the parent.
create policy "Parents can view own children" on public.children for select using (auth.uid() = parent_id);
create policy "Parents can insert own children" on public.children for insert with check (auth.uid() = parent_id);
create policy "Parents can update own children" on public.children for update using (auth.uid() = parent_id);
create policy "Parents can delete own children" on public.children for delete using (auth.uid() = parent_id);

-- Child classes: reachable only through a child you own.
create policy "Parents can view own child classes" on public.child_classes for select
  using (exists (select 1 from public.children c where c.id = child_id and c.parent_id = auth.uid()));
create policy "Parents can manage own child classes" on public.child_classes for all
  using (exists (select 1 from public.children c where c.id = child_id and c.parent_id = auth.uid()))
  with check (exists (select 1 from public.children c where c.id = child_id and c.parent_id = auth.uid()));

-- Bookings: owned by the parent.
create policy "Parents can view own bookings" on public.bookings for select using (auth.uid() = parent_id);
create policy "Parents can insert own bookings" on public.bookings for insert with check (auth.uid() = parent_id);
create policy "Parents can update own bookings" on public.bookings for update using (auth.uid() = parent_id);

-- Conversations: owned by the parent.
create policy "Parents can view own conversations" on public.conversations for select using (auth.uid() = parent_id);
create policy "Parents can insert own conversations" on public.conversations for insert with check (auth.uid() = parent_id);

-- Messages: reachable only through a conversation you own.
create policy "Parents can view own messages" on public.messages for select
  using (exists (select 1 from public.conversations c where c.id = conversation_id and c.parent_id = auth.uid()));
create policy "Parents can insert own messages" on public.messages for insert
  with check (exists (select 1 from public.conversations c where c.id = conversation_id and c.parent_id = auth.uid()));

-- FUNDILINK 10.0: PostgreSQL/Supabase schema foundation.
-- Review, test and apply in a non-production Supabase project first.
create extension if not exists pgcrypto;
create type public.user_role as enum ('customer','fundi','supplier','admin');
create type public.job_status as enum ('open','quoted','accepted','in_progress','completed','cancelled','disputed');
create type public.payment_route as enum ('direct','platform');
create type public.payment_status as enum ('pending','processing','paid','failed','refunded','disputed');
create type public.quote_status as enum ('pending','accepted','rejected','withdrawn');

create table public.profiles(
 id uuid primary key references auth.users(id) on delete cascade,
 role public.user_role not null default 'customer',
 full_name text not null,
 phone text,
 country_code char(2) not null default 'TZ',
 preferred_language text not null default 'sw',
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.service_categories(
 id uuid primary key default gen_random_uuid(), name text not null, slug text unique not null,
 icon text, country_code char(2), active boolean not null default true
);
create table public.fundi_profiles(
 id uuid primary key default gen_random_uuid(),
 user_id uuid unique not null references public.profiles(id) on delete cascade,
 business_name text, bio text, years_experience int not null default 0 check(years_experience between 0 and 60),
 service_area text, country_code char(2) not null default 'TZ',
 latitude numeric(10,7), longitude numeric(10,7),
 verification_status text not null default 'unverified' check(verification_status in('unverified','pending','verified','rejected')),
 available boolean not null default true, created_at timestamptz not null default now()
);
create table public.fundi_skills(
 fundi_id uuid references public.fundi_profiles(id) on delete cascade,
 category_id uuid references public.service_categories(id),
 primary key(fundi_id,category_id)
);
create table public.jobs(
 id uuid primary key default gen_random_uuid(), customer_id uuid not null references public.profiles(id),
 category_id uuid not null references public.service_categories(id),
 title text not null, description text not null, country_code char(2) not null default 'TZ',
 location_text text not null, latitude numeric(10,7), longitude numeric(10,7),
 budget_minor bigint check(budget_minor is null or budget_minor>=0), currency_code char(3) not null default 'TZS',
 preferred_timing text, status public.job_status not null default 'open',
 created_at timestamptz not null default now()
);
create table public.job_media(
 id uuid primary key default gen_random_uuid(), job_id uuid not null references public.jobs(id) on delete cascade,
 storage_path text not null, media_type text not null check(media_type in('image','video')), created_at timestamptz default now()
);
create table public.quotations(
 id uuid primary key default gen_random_uuid(), job_id uuid not null references public.jobs(id) on delete cascade,
 fundi_id uuid not null references public.fundi_profiles(id), amount_minor bigint not null check(amount_minor>=0),
 currency_code char(3) not null, description text not null, estimated_days int,
 status public.quote_status not null default 'pending', created_at timestamptz not null default now(),
 unique(job_id,fundi_id)
);
create table public.bookings(
 id uuid primary key default gen_random_uuid(), job_id uuid unique not null references public.jobs(id),
 quotation_id uuid not null references public.quotations(id), scheduled_at timestamptz,
 status text not null default 'scheduled' check(status in('scheduled','in_progress','completed','cancelled')),
 completion_confirmed_by_customer boolean not null default false, created_at timestamptz default now()
);
create table public.payments(
 id uuid primary key default gen_random_uuid(), booking_id uuid not null references public.bookings(id),
 payer_id uuid not null references public.profiles(id), fundi_id uuid not null references public.fundi_profiles(id),
 route public.payment_route not null, provider text, provider_reference text,
 amount_minor bigint not null check(amount_minor>=0), platform_fee_minor bigint not null default 0 check(platform_fee_minor>=0),
 currency_code char(3) not null, status public.payment_status not null default 'pending',
 created_at timestamptz default now()
);
create table public.reviews(
 id uuid primary key default gen_random_uuid(), booking_id uuid unique not null references public.bookings(id),
 customer_id uuid not null references public.profiles(id), fundi_id uuid not null references public.fundi_profiles(id),
 rating int not null check(rating between 1 and 5), comment text, created_at timestamptz default now()
);
create table public.suppliers(
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references public.profiles(id),
 business_name text not null, category text not null, country_code char(2) not null default 'TZ',
 service_area text not null, description text, contact_phone text, active boolean not null default true,
 created_at timestamptz default now()
);
create table public.disputes(
 id uuid primary key default gen_random_uuid(), booking_id uuid not null references public.bookings(id),
 opened_by uuid not null references public.profiles(id), reason text not null, details text not null,
 status text not null default 'open' check(status in('open','under_review','resolved','rejected')),
 resolution text, created_at timestamptz default now()
);
create table public.notifications(
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id),
 title text not null, body text not null, read_at timestamptz, created_at timestamptz default now()
);
create index jobs_category_status_idx on public.jobs(category_id,status);
create index jobs_customer_idx on public.jobs(customer_id);
create index quotes_job_idx on public.quotations(job_id);
create index fundi_geo_idx on public.fundi_profiles(country_code,latitude,longitude);
create index supplier_geo_idx on public.suppliers(country_code,service_area);

-- SECURITY GATE BEFORE PRODUCTION:
-- Enable RLS on every table and add least-privilege policies.
-- Customers may read/write only their own profile and jobs.
-- Fundi may update only their own fundi profile and submit quotes for eligible jobs.
-- Only booking participants may see booking/payment details.
-- Reviews require a completed booking and the actual customer.
-- Admin actions must be server-authorised, never based only on a client role field.
-- Verify payment-provider webhooks server-side; never trust client payment status.
-- Never ship Supabase service_role keys in an app.

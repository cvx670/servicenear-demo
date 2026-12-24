create extension if not exists pgcrypto;

create table if not exists public.providers (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  name text not null check (char_length(name) between 2 and 100),
  service text not null check (char_length(service) between 2 and 160),
  category text not null,
  area text not null check (char_length(area) between 2 and 120),
  price text not null check (char_length(price) between 1 and 40),
  rating numeric(2,1) not null default 0 check (rating between 0 and 5),
  reviews integer not null default 0 check (reviews >= 0),
  availability text not null default 'New listing',
  map_x numeric(5,2) not null check (map_x between 8 and 92),
  map_y numeric(5,2) not null check (map_y between 18 and 82),
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  contact_phone text check (contact_phone is null or char_length(contact_phone) <= 40),
  contact_email text check (contact_email is null or char_length(contact_email) <= 254)
);

alter table public.providers drop constraint if exists providers_category_check;
alter table public.providers add constraint providers_category_check check (category in ('Healthcare', 'Home repair', 'Education', 'Beauty', 'Engineering & Architecture', 'Business & Finance', 'Hospitality & Food', 'Travel & Events', 'Transport & Logistics', 'Agriculture & Environment', 'Public & Community', 'Media & Creative Arts', 'Fitness & Wellness', 'Cleaning & Care', 'Technology & IT', 'Writing & Translation', 'Marketing & Sales', 'Design & Creative', 'Legal & Administration'));

alter table public.providers add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table public.providers add column if not exists latitude double precision check (latitude between -90 and 90);
alter table public.providers add column if not exists longitude double precision check (longitude between -180 and 180);
alter table public.providers add column if not exists contact_phone text check (contact_phone is null or char_length(contact_phone) <= 40);
alter table public.providers add column if not exists contact_email text check (contact_email is null or char_length(contact_email) <= 254);
alter table public.providers alter column owner_id set default auth.uid();
alter table public.providers enable row level security;

create table if not exists public.provider_reviews (
  id uuid primary key default gen_random_uuid(),
  provider_id uuid not null references public.providers(id) on delete cascade,
  created_at timestamptz not null default now(),
  reviewer_name text not null default 'Customer' check (char_length(reviewer_name) between 1 and 80),
  rating smallint not null check (rating between 1 and 5),
  comment text not null check (char_length(comment) between 3 and 1000)
);
alter table public.provider_reviews enable row level security;

create or replace function public.update_provider_rating_from_review()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  update public.providers
  set rating = round(((rating * reviews) + new.rating)::numeric / (reviews + 1), 1),
      reviews = reviews + 1
  where id = new.provider_id;
  return new;
end;
$$;
drop trigger if exists provider_review_updates_rating on public.provider_reviews;
create trigger provider_review_updates_rating
  after insert on public.provider_reviews
  for each row execute function public.update_provider_rating_from_review();

drop policy if exists "Public can read provider reviews" on public.provider_reviews;
drop policy if exists "Anyone can submit provider reviews" on public.provider_reviews;
create policy "Public can read provider reviews"
  on public.provider_reviews for select to anon, authenticated using (true);
create policy "Anyone can submit provider reviews"
  on public.provider_reviews for insert to anon, authenticated
  with check (rating between 1 and 5 and char_length(comment) between 3 and 1000);

create table if not exists public.subscriptions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plan text not null check (plan in ('Starter', 'Growth')),
  stripe_customer_id text,
  stripe_subscription_id text unique,
  status text not null,
  current_period_end timestamptz,
  updated_at timestamptz not null default now()
);
alter table public.subscriptions enable row level security;

create or replace function public.has_active_subscription()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status in ('active', 'trialing')
      and (s.current_period_end is null or s.current_period_end > now())
  );
$$;

create or replace function public.can_add_provider_listing()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status in ('active', 'trialing')
      and (s.current_period_end is null or s.current_period_end > now())
      and (s.plan = 'Growth' or (
        s.plan = 'Starter' and
        (select count(*) from public.providers p where p.owner_id = (select auth.uid())) < 3
      ))
  );
$$;

create or replace function public.owner_has_active_subscription(target_user uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.subscriptions s
    where s.user_id = target_user
      and s.status in ('active', 'trialing')
      and (s.current_period_end is null or s.current_period_end > now())
  );
$$;

revoke all on function public.has_active_subscription() from public, anon;
revoke all on function public.can_add_provider_listing() from public, anon;
revoke all on function public.owner_has_active_subscription(uuid) from public;
grant execute on function public.has_active_subscription() to authenticated;
grant execute on function public.can_add_provider_listing() to authenticated;
grant execute on function public.owner_has_active_subscription(uuid) to anon, authenticated;

drop policy if exists "Anyone can view providers" on public.providers;
drop policy if exists "Anyone can publish a provider listing" on public.providers;
drop policy if exists "Public can view providers" on public.providers;
drop policy if exists "Owners can create provider listings" on public.providers;
drop policy if exists "Owners can edit provider listings" on public.providers;
drop policy if exists "Owners can remove provider listings" on public.providers;
drop policy if exists "Workers can create provider listings" on public.providers;
drop policy if exists "Workers can view their subscription" on public.subscriptions;

create policy "Public can view providers"
  on public.providers for select to anon, authenticated
  using (owner_id is null or owner_id = (select auth.uid()) or public.owner_has_active_subscription(owner_id));
create policy "Workers can create provider listings"
  on public.providers for insert to authenticated
  with check (owner_id = (select auth.uid()) and public.can_add_provider_listing());
create policy "Owners can edit provider listings"
  on public.providers for update to authenticated
  using (owner_id = (select auth.uid()) and public.has_active_subscription())
  with check (owner_id = (select auth.uid()) and public.has_active_subscription());
create policy "Owners can remove provider listings"
  on public.providers for delete to authenticated
  using (owner_id = (select auth.uid()));
create policy "Workers can view their subscription"
  on public.subscriptions for select to authenticated
  using (user_id = (select auth.uid()));

grant usage on schema public to anon, authenticated;
grant select on public.providers to anon, authenticated;
grant insert, update, delete on public.providers to authenticated;
grant select on public.subscriptions to authenticated;
grant select, insert on public.provider_reviews to anon, authenticated;

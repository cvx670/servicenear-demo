alter table public.providers drop constraint if exists providers_category_check;
alter table public.providers
  add constraint providers_category_check
  check (category in ('Healthcare', 'Home repair', 'Education', 'Beauty', 'Engineering & Architecture', 'Business & Finance', 'Hospitality & Food', 'Travel & Events', 'Transport & Logistics', 'Agriculture & Environment', 'Public & Community', 'Media & Creative Arts', 'Fitness & Wellness', 'Cleaning & Care', 'Technology & IT', 'Writing & Translation', 'Marketing & Sales', 'Design & Creative', 'Legal & Administration'));

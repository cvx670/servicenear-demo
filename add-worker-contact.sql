alter table public.providers
  add column if not exists contact_phone text check (contact_phone is null or char_length(contact_phone) <= 40),
  add column if not exists contact_email text check (contact_email is null or char_length(contact_email) <= 254);

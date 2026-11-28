-- reviews.user_id references auth.users, so PostgREST cannot embed profiles(full_name).
-- Add an explicit FK to public.profiles (1:1 with auth.users) to enable the embed.
alter table public.reviews
  add constraint reviews_user_profile_fk
  foreign key (user_id) references public.profiles (id) on delete cascade;

-- EMERGENCY ROLLBACK ONLY for 20261213224653_multi_user_access.sql.
-- Restores the access rules as they were before it, which left the public tables OPEN to anyone
-- holding the anon key. Use only to get the previous API version working again, briefly.
-- The added columns (accounts.approved, accounts.shared_project_ids, energy_choices.id_project)
-- are kept: they are harmless to the previous code.
begin;

drop trigger if exists on_auth_user_created on auth.users;
drop trigger if exists projects_protect_owner on public.projects;

drop policy if exists accounts_select_own on public.accounts;
drop policy if exists projects_select on public.projects;
drop policy if exists projects_insert on public.projects;
drop policy if exists projects_update on public.projects;
drop policy if exists projects_delete on public.projects;
drop policy if exists scans_all on public.scans;
drop policy if exists dpe_all on public.dpe;
drop policy if exists energy_choices_all on public.energy_choices;
drop policy if exists project_files_select on storage.objects;
drop policy if exists project_files_insert on storage.objects;
drop policy if exists project_files_update on storage.objects;
drop policy if exists project_files_delete on storage.objects;

alter table public.accounts       disable row level security;
alter table public.projects       disable row level security;
alter table public.scans          disable row level security;
alter table public.dpe            disable row level security;
alter table public.energy_choices disable row level security;
grant insert, update, delete on public.accounts to anon, authenticated;

-- public.accounts had one (inactive, since RLS was off) policy
create policy mypolicy on public.accounts for select to public using (auth.uid() = "user");

create policy "Projects documents deletion by users flreew_0" on storage.objects
  for delete to authenticated using (bucket_id = 'documents' and auth.uid() is not null);
create policy "Projets documents adding by users flreew_0" on storage.objects
  for insert to authenticated with check (bucket_id = 'documents' and auth.uid() is not null);
create policy "Projets documents retrieval by users flreew_0" on storage.objects
  for select to authenticated using (bucket_id = 'documents' and auth.uid() is not null);
create policy "Projets documents update  by users flreew_0" on storage.objects
  for update to authenticated using (bucket_id = 'documents' and auth.uid() is not null);
create policy "server-operations 1mnl3fw_0" on storage.objects
  for insert to public with check (bucket_id = 'project-images');
create policy "server-operations 1mnl3fw_1" on storage.objects
  for update to public using (bucket_id = 'project-images');
create policy "server-operations 1mnl3fw_2" on storage.objects
  for delete to public using (bucket_id = 'project-images');
create policy "server-operations 1mnl3fw_3" on storage.objects
  for select to public using (bucket_id = 'project-images');

commit;

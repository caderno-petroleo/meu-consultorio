-- Estrutura do Supabase (já aplicada no projeto meu-consultorio). "dados" recebe só conteúdo criptografado no aparelho.
create table public.registros (
  dono uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null check (length(id) <= 200),
  dados jsonb not null,
  mod bigint not null,
  apagado boolean not null default false,
  srv timestamptz not null default now(),
  primary key (dono, id)
);
alter table public.registros enable row level security;
revoke all on public.registros from anon, authenticated;
grant select, insert, update on public.registros to authenticated;
create policy so_o_dono on public.registros for all to authenticated
  using (dono = (select auth.uid())) with check (dono = (select auth.uid()));
create index registros_srv on public.registros (dono, srv, id);
create function public.carimba() returns trigger language plpgsql set search_path = '' as
$$ begin new.srv := pg_catalog.clock_timestamp(); return new; end $$;
revoke all on function public.carimba() from public, anon, authenticated;
create trigger registros_carimba before insert or update on public.registros
  for each row execute function public.carimba();

-- Anexos: arquivos já criptografados no aparelho, em pasta privada de cada conta
insert into storage.buckets (id, name, public, file_size_limit) values ('anexos','anexos',false,12582912);
create policy anexos_le on storage.objects for select to authenticated using (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy anexos_cria on storage.objects for insert to authenticated with check (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy anexos_troca on storage.objects for update to authenticated using (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text) with check (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy anexos_apaga on storage.objects for delete to authenticated using (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);

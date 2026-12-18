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

-- Página da contadora: meses criptografados pelo app; ela entra por convite e só grava marcas de emissão
create table public.contab(id text primary key check(length(id) between 16 and 40), dono uuid not null default auth.uid() references auth.users(id) on delete cascade, acesso text, convite text, convite_ate timestamptz, ativo boolean not null default true, entrou timestamptz, visto timestamptz, criado timestamptz not null default now());
create index on public.contab(dono);
create table public.contab_meses(canal text not null references public.contab(id) on delete cascade, mes text not null check(mes ~ '^\d{4}-\d{2}$'), dados jsonb not null check(pg_column_size(dados)<900000), mod timestamptz not null default now(), primary key(canal,mes));
create table public.contab_marcas(canal text not null references public.contab(id) on delete cascade, id text not null check(length(id) between 16 and 60), dados jsonb not null check(pg_column_size(dados)<4000), mod timestamptz not null default now(), primary key(canal,id));
alter table public.contab enable row level security; alter table public.contab_meses enable row level security; alter table public.contab_marcas enable row level security;
revoke all on public.contab,public.contab_meses,public.contab_marcas from anon,authenticated;
grant select,insert,update,delete on public.contab,public.contab_meses to authenticated;
grant select on public.contab_marcas to authenticated;
create policy dono on public.contab for all to authenticated using(dono=(select auth.uid())) with check(dono=(select auth.uid()));
create policy dono on public.contab_meses for all to authenticated using(canal in(select id from public.contab where dono=(select auth.uid()))) with check(canal in(select id from public.contab where dono=(select auth.uid())));
create policy le on public.contab_marcas for select to authenticated using(canal in(select id from public.contab where dono=(select auth.uid())));
create function public.contab_ok(c text, t text) returns void language plpgsql security definer set search_path='' as $$
begin
 if not exists(select 1 from public.contab where id=c and ativo and acesso=encode(sha256(convert_to(t,'UTF8')),'hex')) then raise exception 'acesso encerrado' using errcode='42501'; end if;
end $$;
create function public.contab_entra(c text, conv text, novo text) returns boolean language plpgsql security definer set search_path='' as $$
begin
 if novo !~ '^[0-9a-f]{64}$' then return false; end if;
 update public.contab set acesso=novo, convite=null, convite_ate=null, entrou=now(), visto=now() where id=c and ativo and convite=encode(sha256(convert_to(conv,'UTF8')),'hex') and convite_ate>now();
 return found;
end $$;
create function public.contab_le(c text, t text) returns jsonb language plpgsql security definer set search_path='' as $$
begin
 perform public.contab_ok(c,t);
 update public.contab set visto=now() where id=c;
 return jsonb_build_object('meses',coalesce((select jsonb_agg(jsonb_build_object('mes',mes,'dados',dados,'mod',mod) order by mes) from public.contab_meses where canal=c),'[]'::jsonb),'marcas',coalesce((select jsonb_agg(jsonb_build_object('id',id,'dados',dados,'mod',mod)) from public.contab_marcas where canal=c),'[]'::jsonb));
end $$;
create function public.contab_marca(c text, t text, i text, d jsonb) returns timestamptz language plpgsql security definer set search_path='' as $$
declare m timestamptz;
begin
 perform public.contab_ok(c,t);
 if (select count(*) from public.contab_marcas where canal=c)>=20000 then raise exception 'limite'; end if;
 insert into public.contab_marcas(canal,id,dados,mod) values(c,i,d,clock_timestamp()) on conflict(canal,id) do update set dados=excluded.dados,mod=excluded.mod returning mod into m;
 return m;
end $$;
revoke execute on function public.contab_ok(text,text) from public,anon,authenticated;
revoke execute on function public.contab_entra(text,text,text),public.contab_le(text,text),public.contab_marca(text,text,text,jsonb) from public,authenticated;
grant execute on function public.contab_entra(text,text,text),public.contab_le(text,text),public.contab_marca(text,text,text,jsonb) to anon;

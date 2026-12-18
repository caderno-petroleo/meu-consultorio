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

-- Diário do paciente. Conteúdo criptografado nos aparelhos. O paciente não tem conta: só usa as funções abaixo, com acesso secreto
create table public.diarios(id text primary key check(length(id) between 16 and 40), dono uuid not null default auth.uid() references auth.users(id) on delete cascade, acesso text, convite text, convite_ate timestamptz, ativo boolean not null default true, entrou timestamptz, visto timestamptz, criado timestamptz not null default now());
create index on public.diarios(dono);
create table public.diario_itens(id text primary key check(length(id) between 16 and 40), canal text not null references public.diarios(id) on delete cascade, autor text not null check(autor in('p','t')), dados jsonb not null, apagado boolean not null default false, criado timestamptz not null default now(), mod timestamptz not null default now(), check(pg_column_size(dados)<60000));
create index on public.diario_itens(canal,mod);
create table public.diario_midias(id text primary key check(length(id) between 16 and 40), canal text not null references public.diarios(id) on delete cascade, item text not null, autor text not null check(autor in('p','t')), corpo text not null check(length(corpo)<4000000), tam int generated always as(length(corpo)) stored, criado timestamptz not null default now());
create index on public.diario_midias(canal,item);
alter table public.diarios enable row level security; alter table public.diario_itens enable row level security; alter table public.diario_midias enable row level security;
revoke all on public.diarios,public.diario_itens,public.diario_midias from anon,authenticated;
grant select,insert,update,delete on public.diarios to authenticated;
grant select,insert,update(dados,apagado,mod),delete on public.diario_itens to authenticated;
grant select,insert,delete on public.diario_midias to authenticated;
create policy dono on public.diarios for all to authenticated using(dono=(select auth.uid())) with check(dono=(select auth.uid()));
create policy le on public.diario_itens for select to authenticated using(canal in(select id from public.diarios where dono=(select auth.uid())));
create policy cria on public.diario_itens for insert to authenticated with check(autor='t' and canal in(select id from public.diarios where dono=(select auth.uid())));
create policy troca on public.diario_itens for update to authenticated using(autor='t' and canal in(select id from public.diarios where dono=(select auth.uid()))) with check(autor='t');
create policy le on public.diario_midias for select to authenticated using(canal in(select id from public.diarios where dono=(select auth.uid())));
create policy cria on public.diario_midias for insert to authenticated with check(autor='t' and canal in(select id from public.diarios where dono=(select auth.uid())));
create policy apaga on public.diario_midias for delete to authenticated using(autor='t' and canal in(select id from public.diarios where dono=(select auth.uid())));

create function public.diario_entra(c text, conv text, novo text) returns boolean language plpgsql security definer set search_path='' as $$
begin
 if novo !~ '^[0-9a-f]{64}$' then return false; end if;
 update public.diarios set acesso=novo, convite=null, convite_ate=null, entrou=now(), visto=now() where id=c and ativo and convite=encode(sha256(convert_to(conv,'UTF8')),'hex') and convite_ate>now();
 return found;
end $$;
create function public.diario_ok(c text, t text) returns void language plpgsql security definer set search_path='' as $$
begin
 if not exists(select 1 from public.diarios where id=c and ativo and acesso=encode(sha256(convert_to(t,'UTF8')),'hex')) then raise exception 'acesso encerrado' using errcode='42501'; end if;
end $$;
create function public.diario_le(c text, t text, desde timestamptz default '-infinity') returns jsonb language plpgsql security definer set search_path='' as $$
begin
 perform public.diario_ok(c,t);
 update public.diarios set visto=now() where id=c;
 return jsonb_build_object('agora',now(),'itens',coalesce((select jsonb_agg(to_jsonb(x)) from(select id,autor,dados,apagado,criado,mod from public.diario_itens where canal=c and mod>desde order by mod desc limit 2000)x),'[]'::jsonb));
end $$;
create function public.diario_poe(c text, t text, i text, d jsonb) returns void language plpgsql security definer set search_path='' as $$
begin
 perform public.diario_ok(c,t);
 if (select count(*) from public.diario_itens where canal=c and autor='p' and criado>now()-interval '1 day')>=200 then raise exception 'limite do dia'; end if;
 insert into public.diario_itens(id,canal,autor,dados) values(i,c,'p',d) on conflict(id) do nothing;
end $$;
create function public.diario_apaga(c text, t text, i text) returns void language plpgsql security definer set search_path='' as $$
begin
 perform public.diario_ok(c,t);
 update public.diario_itens set apagado=true,dados='{}',mod=now() where id=i and canal=c and autor='p';
 if found then delete from public.diario_midias where canal=c and item=i and autor='p'; end if;
end $$;
create function public.diario_midia_poe(c text, t text, m text, i text, b text) returns void language plpgsql security definer set search_path='' as $$
begin
 perform public.diario_ok(c,t);
 delete from public.diario_midias x where x.canal=c and x.autor='p' and x.criado<now()-interval '1 day' and not exists(select 1 from public.diario_itens y where y.id=x.item);
 if (select coalesce(sum(tam),0) from public.diario_midias where canal=c)+length(b)>60000000 then raise exception 'caderno cheio'; end if;
 insert into public.diario_midias(id,canal,item,autor,corpo) values(m,c,i,'p',b) on conflict(id) do nothing;
end $$;
create function public.diario_midia_le(c text, t text, m text) returns text language plpgsql security definer set search_path='' as $$
begin
 perform public.diario_ok(c,t);
 return (select corpo from public.diario_midias where id=m and canal=c);
end $$;
revoke execute on function public.diario_ok(text,text) from public,anon,authenticated;
revoke execute on function public.diario_entra(text,text,text),public.diario_le(text,text,timestamptz),public.diario_poe(text,text,text,jsonb),public.diario_apaga(text,text,text),public.diario_midia_poe(text,text,text,text,text),public.diario_midia_le(text,text,text) from public,authenticated;
grant execute on function public.diario_entra(text,text,text),public.diario_le(text,text,timestamptz),public.diario_poe(text,text,text,jsonb),public.diario_apaga(text,text,text),public.diario_midia_poe(text,text,text,text,text),public.diario_midia_le(text,text,text) to anon;

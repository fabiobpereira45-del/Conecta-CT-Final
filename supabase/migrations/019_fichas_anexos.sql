-- Documentos anexados à Ficha de Atendimento (certidão de nascimento, RG, comprovante de
-- residência, fotos…). O arquivo fica na própria linha (data URL em texto): o app reduz as
-- fotos e limita PDFs a 2 MB, então cada anexo pesa poucas centenas de KB.
--
-- Quem enxerga/insere/apaga um anexo é quem enxerga a ficha do mesmo protocolo: as políticas
-- consultam a tabela fichas, então as regras de acesso da 005 valem aqui também, sem repetir.
-- (Dados de crianças: nenhum acesso para o papel anon.)
create table if not exists fichas_anexos (
  id             uuid primary key default gen_random_uuid(),
  protocolo      text not null,
  categoria      text,
  nome           text not null,
  mime           text not null,
  tamanho        integer,
  dados          text not null,
  enviado_por    text,
  enviado_por_id uuid,
  created_at     timestamptz not null default now()
);
create index if not exists idx_fichas_anexos_protocolo on fichas_anexos (protocolo, created_at);

alter table fichas_anexos enable row level security;
revoke all on fichas_anexos from anon;

drop policy if exists fichas_anexos_select on fichas_anexos;
create policy fichas_anexos_select on fichas_anexos for select to authenticated
  using (exists (select 1 from fichas f where f.protocolo = fichas_anexos.protocolo));

drop policy if exists fichas_anexos_insert on fichas_anexos;
create policy fichas_anexos_insert on fichas_anexos for insert to authenticated
  with check (exists (select 1 from fichas f where f.protocolo = fichas_anexos.protocolo));

drop policy if exists fichas_anexos_delete on fichas_anexos;
create policy fichas_anexos_delete on fichas_anexos for delete to authenticated
  using (exists (select 1 from fichas f where f.protocolo = fichas_anexos.protocolo));

grant select, insert, delete on fichas_anexos to authenticated;

-- Ao excluir uma ficha, apaga também os anexos dela (a política acima não alcançaria, pois a ficha já terá sumido)
create or replace function public.fichas_apagar_anexos() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from fichas_anexos where protocolo = old.protocolo;
  return old;
end $$;

drop trigger if exists trg_fichas_apagar_anexos on fichas;
create trigger trg_fichas_apagar_anexos after delete on fichas
  for each row execute function public.fichas_apagar_anexos();

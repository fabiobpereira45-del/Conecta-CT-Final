-- Permite arquivar requisições de certidão já concluídas: elas saem da lista principal
-- ("Minhas Requisições") e ficam em "Ver arquivadas", de onde podem ser desarquivadas.
alter table requisicoes
  add column if not exists arquivada boolean not null default false;

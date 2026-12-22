create table clientes (
                          id bigint generated always as identity primary key,
                          owner_id text not null default 'joane',
                          nome text not null,
                          telefone text,
                          criado_em timestamptz not null default now()
);

create table produtos (
                          id bigint generated always as identity primary key,
                          owner_id text not null default 'joane',
                          nome text not null,
                          preco_atual numeric(10,2) not null default 0 check (preco_atual >= 0),
                          ativo boolean not null default true,
                          criado_em timestamptz not null default now()
);

create table pedidos (
                         id bigint generated always as identity primary key,
                         owner_id text not null default 'joane',
                         cliente_id bigint not null references clientes(id),
                         data_pedido date not null default current_date,
                         data_prevista date,
                         arte_em timestamptz,
                         producao_em timestamptz,
                         entrega_em timestamptz,
                         pagou boolean not null default false,
                         observacao text,
                         criado_em timestamptz not null default now()
);

create table itens_pedido (
                              id bigint generated always as identity primary key,
                              pedido_id bigint not null references pedidos(id) on delete cascade,
                              produto_id bigint references produtos(id),
                              descricao text not null,
                              quantidade numeric(10,2) not null default 1 check (quantidade > 0),
                              preco_unitario numeric(10,2) not null check (preco_unitario >= 0)
);
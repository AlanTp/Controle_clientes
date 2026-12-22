begin;

-- Apaga testes anteriores para poder rodar de novo sem duplicar
delete from pedidos
where cliente_id in (select id from clientes where nome like '[TESTE]%');
delete from clientes where nome like '[TESTE]%';
delete from produtos where nome like '[TESTE]%';

with
    maria as (
insert into clientes (nome, telefone)
values ('[TESTE] Maria Exemplo', '11999990001')
    returning id
    ),
    carlos as (
insert into clientes (nome)
values ('[TESTE] Carlos Exemplo')
    returning id
    ),
    ana as (
insert into clientes (nome)
values ('[TESTE] Ana Exemplo')
    returning id
    ),
    caneca as (
insert into produtos (nome, preco_atual)
values ('[TESTE] Caneca personalizada', 35.00)
    returning id
    ),
    camiseta as (
insert into produtos (nome, preco_atual)
values ('[TESTE] Camiseta personalizada', 60.00)
    returning id
    ),
    chaveiro as (
insert into produtos (nome, preco_atual)
values ('[TESTE] Chaveiro', 12.00)
    returning id
    ),
    pedido_maria as (
insert into pedidos (cliente_id, data_pedido, data_prevista, arte_em, producao_em, pagou, observacao)
select id, current_date - 10, current_date - 2, now() - interval '8 days', now() - interval '5 days', false, 'Pedido de teste atrasado'
from maria
    returning id
    ),
    pedido_carlos as (
insert into pedidos (cliente_id, data_pedido, data_prevista, arte_em, pagou, observacao)
select id, current_date - 3, current_date, now() - interval '1 day', true, 'Pedido de teste que vence hoje'
from carlos
    returning id
    ),
    pedido_ana as (
insert into pedidos (cliente_id, data_pedido, data_prevista, arte_em, producao_em, entrega_em, pagou, observacao)
select id, current_date - 15, current_date - 7, now() - interval '14 days', now() - interval '10 days', now() - interval '7 days', true, 'Pedido de teste entregue'
from ana
    returning id
    )
insert into itens_pedido (pedido_id, produto_id, descricao, quantidade, preco_unitario)
select pm.id, c.id, 'Caneca personalizada', 2, 30.00 from pedido_maria pm, caneca c
union all
select pm.id, ch.id, 'Chaveiro', 1, 12.00 from pedido_maria pm, chaveiro ch
union all
select pc.id, ca.id, 'Camiseta personalizada', 1, 60.00 from pedido_carlos pc, camiseta ca
union all
select pa.id, ch.id, 'Chaveiro', 3, 12.00 from pedido_ana pa, chaveiro ch;

commit;

-- Consulta que simula a tela principal de pedidos
select
    p.id,
    c.nome as cliente,
    p.data_prevista,
    case
        when p.entrega_em is not null then 'ENTREGUE'
        when p.data_prevista is null then 'SEM DATA'
        when p.data_prevista < current_date then 'ATRASADO'
        when p.data_prevista = current_date then 'VENCE HOJE'
        else 'EM DIA'
        end as situacao,
    p.pagou,
    sum(i.quantidade * i.preco_unitario) as total
from pedidos p
         join clientes c on c.id = p.cliente_id
         join itens_pedido i on i.pedido_id = p.id
where p.owner_id = 'joane'
group by p.id, c.nome, p.data_prevista, p.entrega_em, p.pagou
order by p.data_prevista;
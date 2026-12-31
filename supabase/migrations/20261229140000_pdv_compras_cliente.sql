-- Troca sem comprovante: compras da cliente nas duas lojas (só leitura, só donos e lojas)
create or replace function public.pdv_compras_cliente(p_cliente uuid)
returns jsonb language sql stable security definer set search_path to '' as $$
  select case when not public.shai_pdv() then '[]'::jsonb else coalesce((
    select jsonb_agg(jsonb_build_object('codigo', v.codigo, 'data', v.data, 'loja', v.loja, 'total', v.total,
      'itens', (select coalesce(jsonb_agg(i->>'nome'), '[]'::jsonb) from jsonb_array_elements(v.itens) i)) order by v.criado_em desc)
    from (select * from public.pdv_vendas where cliente_id = p_cliente and codigo is not null
            and status not in ('cancelar', 'cancelada') order by criado_em desc limit 20) v), '[]'::jsonb) end
$$;
revoke execute on function public.pdv_compras_cliente(uuid) from public, anon;
grant execute on function public.pdv_compras_cliente(uuid) to authenticated;

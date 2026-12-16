-- models/marts/mart_ofd_items.sql
{{ config(
    materialized='table',
    schema='mart',
    alias='mart_ofd_items',
    tags=['mart', 'ofd']
) }}

/*
  Позиции ОФД с привязкой к документам.
  summ_sale_item = item_cost_1043 (эквивалент summ_sale_item из продаж)
  product_uid заполняется актуальным значением из stg.stg_ref_nomenclature
  по product_key_from_dwh. Если сопоставление не найдено — NULL.
*/

with positions as (
    select
        p.*,
        p.item_cost_1043 as summ_sale_item,
        d.full_match,
        d.doc_number_sales
    from {{ ref('stg_ofd_check_positions__check_positions') }} p
    left join {{ ref('mart_ofd_docs') }} d
        on p.kkt_reg_number_1037 = d.kkt_reg_number_1037
       and p.fpd_1077 = d.fpd_1077
),

nomenclature as (
    select
        product_key,
        product_uid as product_uid_1c
    from {{ ref('stg_ref_nomenclature') }}
)

select
    p.*,
    n.product_uid_1c as product_uid
from positions p
left join nomenclature n
    on p.product_key_from_dwh = n.product_key
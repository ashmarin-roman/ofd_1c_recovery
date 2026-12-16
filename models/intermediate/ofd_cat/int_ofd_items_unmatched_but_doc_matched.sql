-- models/intermediate/ofd_cat/int_ofd_items_unmatched_but_doc_matched.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_ofd_items_unmatched_but_doc_matched',
    tags=['int', 'ofd_cat', 'nomenclature']
) }}

-- Позиции ОФД без кода номенклатуры DWH,
-- но принадлежащие документам с полным совпадением (full_match = 1)

with matched_docs as (
    select distinct
        kkt_reg_number_1037,
        fpd_1077,
        category_for_dwh,
        doc_number
    from {{ ref('mart_matched_docs') }}
    where full_match = 1
),

ofd_items as (
    select *
    from {{ ref('mart_ofd_items') }}
    where product_key_from_dwh is null
       or product_key_from_dwh = ''
)

select
    i.kkt_reg_number_1037,
    i.fpd_1077,
    i.item_name_1030,
    i.item_quantity_1023,
    i.item_cost_1043,
    i.summ_sale_item,
    i.product_key_from_dwh,
    i.full_match,
    i.doc_number_sales,
    i.datetime_1012,
    m.category_for_dwh
from ofd_items i
inner join matched_docs m
    on  i.kkt_reg_number_1037 = m.kkt_reg_number_1037
    and i.fpd_1077            = m.fpd_1077
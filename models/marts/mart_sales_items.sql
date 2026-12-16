-- models/marts/mart_sales_items.sql
{{ config(
    materialized='table',
    schema='mart',
    alias='mart_sales_items',
    tags=['mart', 'sales']
) }}

/*
  Позиции продаж с привязкой к документам (полная, для загрузки в 1С).
  product_uid перезаполняется актуальными значениями из справочника 1С (stg.stg_ref_nomenclature)
  по product_key. Если сопоставление не найдено — остаётся исходное значение.
*/

with sales as (
    select
        s.*,
        d.full_match,
        d.doc_number
    from {{ ref('int_sales__sales') }} s
    left join {{ ref('mart_sales_docs') }} d
        on s.doc_name = d.doc_name
),

nomenclature as (
    select
        product_key,
        product_uid as product_uid_1c
    from {{ ref('stg_ref_nomenclature') }}
    )

select
    s.*,
    n.product_uid_1c as product_uid   -- только актуальный UID из 1С, иначе NULL
from sales s
left join nomenclature n
    on s.product_key = n.product_key
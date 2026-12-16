-- models/intermediate/sales/int_sales_docs__sales.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_sales_docs__sales',
    tags=['sales', 'intermediate']
) }}

-- Документы продаж: группировка + извлечение doc_number + join к matched_docs
with sales as (
    select * from {{ ref('int_sales__sales') }}
),

grouped as (
    select
        date,
        doc_name,
        partner_key,
        is_return_text,
        type_doc_sale_corrected as type_doc_sale,
        organization,
        sum(summ_sale_item) as summ_sale
    from sales
    group by
        date,
        doc_name,
        partner_key,
        is_return_text,
        type_doc_sale_corrected,
        organization
),

with_doc_number as (
    select
        *,
        trim(both ' ' from right(replace(doc_name, ' от 2026', ''), 12)) as doc_number
    from grouped
),

matched as (
    select * from {{ ref('stg_matched_docs') }}
)

select
    d.date,
    d.doc_number,
    d.doc_name,
    d.partner_key,
    d.is_return_text,
    d.type_doc_sale,
    d.organization,
    d.summ_sale,
    coalesce(m.full_match, '0') as full_match,
    m.kkt_reg_number_1037,
    m.fpd_1077
from with_doc_number d
left join matched m
    on d.doc_number = m.doc_number
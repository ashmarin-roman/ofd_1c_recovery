-- models/staging/sales/stg_temp_sales__sales.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_temp_sales__sales',
    tags=['sales', 'staging']
) }}

-- Базовые преобразования temp_sales: сдвиг даты, фильтр периода, чистка столбцов, деление на 100
with source as (
    select * from {{ source('raw', 'cl_etl_04_sales') }}
),

shifted as (
    select
        date - interval '3 hours' as date,
        doc_name,
        partner_key,
        is_return_text,
        type_doc_sale,
        organization,
        seller_key,
        product_key,
        product_count,
        summ_sale_kop
        -- добавьте остальные нужные столбцы
    from source
),

filtered as (
    select
        date,
        doc_name,
        partner_key,
        is_return_text,
        type_doc_sale,
        organization,
        seller_key,
        product_key,
        product_count / 100.0 as product_count,
        summ_sale_kop / 100.0 as summ_sale
    from shifted
    where date >= '2026-09-01'
      and date < '2026-11-01'
)

select * from filtered
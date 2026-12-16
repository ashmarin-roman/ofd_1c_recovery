-- models/staging/sales/stg_nomenclature__sales.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_nomenclature__sales',
    tags=['sales', 'staging']
) }}

-- Номенклатура: union старой и текущей, distinct по product_key
with old_product as (
    select
        product_uid::varchar as product_uid,   -- если нужен текст
        product_key,
        product_article,
        product_name,
        analysis_group
    from {{ source('raw', 'cl_old_bronze_ext_dim_04_01_product_item') }}
),

pg_product as (
    select
        null::varchar as product_uid,
        product_key,
        article as product_article,
        product_name,
        analysis_group
    from {{ source('raw', 'pg_temp_products') }}
),

combined as (
    select * from old_product
    union all
    select * from pg_product
)

select distinct on (product_key)
    product_uid::uuid as product_uid_old_dwh,
    product_key,
    product_article,
    product_name,
    analysis_group
from combined
order by product_key
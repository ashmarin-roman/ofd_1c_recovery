-- models/staging/sales/stg_sellers__sales.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_sellers__sales',
    tags=['sales', 'staging']
) }}

-- Сотрудники: distinct из old_sales + все записи из tab_user_replace (даже если нет в продажах)
with sellers as (
    select distinct
        seller_key,
        seller_name,
        seller_motivation,
        division_name
    from {{ source('raw', 'cl_old_etl_04_sales') }}
    where date >= '2026-09-01'
),

replacements as (
    select
        seller_key,
        user_1c_name,
        division_name
    from {{ ref('tab_user_replace') }}
),

all_keys as (
    select seller_key from sellers
    union
    select seller_key from replacements
)

select
    k.seller_key,
    coalesce(r.user_1c_name, s.seller_name) as seller_name,
    coalesce(r.division_name, s.division_name) as division_name,
    s.seller_motivation
from all_keys k
left join sellers s on k.seller_key = s.seller_key
left join replacements r on k.seller_key = r.seller_key
{{
  config(
    materialized='view',
    schema='stg',
    tags=['staging', '1c', 'ref', 'nomenclature', 'product']
  )
}}

/*
  Staging справочника номенклатуры.
  Источник: raw.ref_nomenclature
  Назначение: чистый справочник для маппинга product_key → product_uid
  Уникальность: product_key (один UID на код)
  При нескольких UID на один код берётся один (произвольный, через distinct on).
*/

with source as (
    select
        product_key,
        product_uid
    from {{ source('raw', 'ref_nomenclature') }}
    where product_uid is not null
      and product_uid <> '00000000-0000-0000-0000-000000000000'::uuid
      and product_key is not null
      and trim(product_key) <> ''
),

deduped as (
    select distinct on (product_key)
        product_key,
        product_uid
    from source
    order by product_key, product_uid
)

select
    product_key,
    product_uid ::uuid as product_uid
from deduped

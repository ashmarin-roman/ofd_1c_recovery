{{
  config(
    materialized='table',
    schema='checks',
    alias='checks_product_key_duplicates',
    tags=['checks', 'debug']
  )
}}

/*
  Проверка дублей по коду номенклатуры в справочнике сопоставления код-UID.
  Источник: raw.ref_nomenclature
  Назначение: список кодов номенклатуры, у которых больше одного UID (для последующей отработки через seed-исключения).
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

duplicates as (
    select
        product_key,
        count(*) as uid_count
    from source
    group by product_key
    having count(*) > 1
)

select
    s.product_key,
    s.product_uid,
    d.uid_count
from source s
inner join duplicates d
    on s.product_key = d.product_key
order by
    d.uid_count desc,
    s.product_key,
    s.product_uid

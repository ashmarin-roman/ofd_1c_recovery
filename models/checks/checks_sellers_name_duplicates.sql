{{
  config(
    materialized='table',
    schema='checks',
    alias='checks_sellers_name_duplicates',
    tags=['checks', 'debug']
  )
}}

/*
  Проверка дублей по ФИО в справочнике продавцов.
  Источник: stg.stg_ref_sellers_clean
  Назначение: список ФИО, у которых больше одного UID (для последующей отработки через seed-исключения).
*/

with source as (
    select
        seller_account_name,
        seller_account_uid
    from {{ ref('stg_ref_sellers_clean') }}
    where seller_account_uid is not null
      and seller_account_uid <> '00000000-0000-0000-0000-000000000000'::uuid
      and seller_account_name is not null
      and trim(seller_account_name) <> ''
),

duplicates as (
    select
        seller_account_name,
        count(*) as uid_count
    from source
    group by seller_account_name
    having count(*) > 1
)

select
    s.seller_account_name,
    s.seller_account_uid,
    d.uid_count
from source s
inner join duplicates d
    on s.seller_account_name = d.seller_account_name
order by
    d.uid_count desc,
    s.seller_account_name,
    s.seller_account_uid

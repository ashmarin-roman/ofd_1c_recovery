{{
  config(
    materialized='view',
    schema='stg',
    tags=['staging', '1c', 'sellers']
  )
}}

/*
  Staging справочника пользователей/продавцов.
  Источник: stg.stg_ref_sellers_clean
  Назначение: чистый справочник для маппинга ФИО → UID учётной записи
  Уникальность: seller_account_name (один UID на ФИО).
  При нескольких UID на одно ФИО берётся один (произвольный, через distinct on).
  Список конфликтных ФИО можно получить отдельным запросом (см. описание).
*/

with source as (
    select
        seller_account_name,
        seller_account_uid,
        seller_person_name,
        seller_person_uid
    from {{ ref('stg_ref_sellers_clean') }}
    where seller_account_uid is not null
      and seller_account_uid <> '00000000-0000-0000-0000-000000000000'::uuid
      and seller_account_name is not null
      and trim(seller_account_name) <> ''
),

-- Один UID на ФИО (берём первый попавшийся)
deduped as (
    select distinct on (seller_account_name)
        seller_account_name,
        seller_account_uid,
        seller_person_name,
        seller_person_uid
    from source
    order by seller_account_name, seller_account_uid
)

select
    seller_account_name,
    seller_account_uid,
    seller_person_name,
    seller_person_uid
from deduped

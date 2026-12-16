{{
  config(
    materialized='view',
    schema='stg',
    tags=['staging', '1c', 'ref', 'sellers']
  )
}}

/*
  Промежуточный staging справочника пользователей/продавцов.
  Источник: raw.ref_sellers
  Исключения: seeds.tab_sellers_exclude (anti-join по seller_uid)
  Назначение: данные после применения исключений, без дедупликации.
  Используется как источник для:
    - stg_ref_sellers (финальная уникальность)
    - checks_sellers_name_duplicates (проверка оставшихся дублей)
*/

with source as (
    select
        seller_account_name,
        seller_account_uid,
        seller_person_name,
        seller_person_uid
    from {{ source('raw', 'ref_sellers') }}
    where seller_account_uid is not null
      and seller_account_uid <> '00000000-0000-0000-0000-000000000000'::uuid
      and seller_account_name is not null
      and trim(seller_account_name) <> ''
),

excluded as (
    select seller_uid::uuid as seller_account_uid
    from {{ ref('tab_sellers_exclude') }}
)

select
    s.seller_account_name,
    s.seller_account_uid,
    s.seller_person_name,
    s.seller_person_uid
from source s
left join excluded e
    on s.seller_account_uid = e.seller_account_uid
where e.seller_account_uid is null

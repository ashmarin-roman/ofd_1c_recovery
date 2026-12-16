{{
  config(
    materialized='view',
    schema='stg',
    tags=['staging', '1c', 'vat']
  )
}}

/*
  Staging справочника ставок НДС.
  Источник: raw.ref_vat_rates
  Назначение: чистый справочник для маппинга (текст / процент → UID)
  Уникальность: vat_uid (основной ключ), vat_name (дополнительно)
*/

with source as (
    select
        vat_name,
        vat_percent,
        vat_uid
    from {{ source('raw', 'ref_vat_rates') }}
    where vat_uid is not null
),

-- Убираем возможные дубликаты по UID (на всякий случай)
deduped as (
    select distinct
        vat_name,
        vat_percent,
        vat_uid
    from source
)

select
    vat_name,
    vat_percent,
    vat_uid
from deduped

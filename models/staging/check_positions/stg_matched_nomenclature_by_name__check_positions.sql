-- models/staging/check_positions/stg_matched_nomenclature_by_name__check_positions.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_matched_nomenclature_by_name__check_positions',
    tags=['check_positions', 'staging']
) }}

-- Сопоставление номенклатур только по наименованию (match_by_document = false)
select distinct
    product_key,
    article,
    name_dwh,
    name_ofd
from {{ source('raw', 'matched_nomenclature') }}
where match_by_document = false
   or match_by_document is null

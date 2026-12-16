-- models/staging/check_positions/stg_matched_nomenclature_by_document__check_positions.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_matched_nomenclature_by_document__check_positions',
    tags=['check_positions', 'staging']
) }}

-- Сопоставление номенклатур по документу (ККТ + ФПД)
select distinct
    product_key,
    article,
    name_dwh,
    name_ofd,
    kkt_reg_number_1037,
    fpd_1077
from {{ source('raw', 'matched_nomenclature') }}
where match_by_document = true

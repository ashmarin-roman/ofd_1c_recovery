-- models/staging/matched/stg_matched_docs.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_matched_docs',
    tags=['stg', 'matched']
) }}

-- Очищенные сопоставленные документы
-- Пока полная копия raw.matched_docs_raw
-- Проверка уникальности выполняется в Excel

select
    source_name,
    kkt_reg_number_1037,
    fpd_1077,
    category_for_dwh,
    doc_number,
    full_match
from {{ source('raw', 'matched_docs_raw') }}
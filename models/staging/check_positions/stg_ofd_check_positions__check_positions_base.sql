-- models/staging/check_positions/stg_ofd_check_positions__check_positions.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_ofd_check_positions__check_positions_base',
    tags=['check_positions', 'staging']
) }}

-- Позиции чеков ОФД с подменой наименования
-- Приоритет: 1) по документу, 2) по наименованию
-- item_name_1030_corrected содержит скорректированное наименование (name_dwh или исходное)
-- product_key_from_dwh заполняется из сопоставления

with positions as (
    select * from {{ source('raw', 'ofd_check_positions') }}
),

nomenclature_by_document as (
    select * from {{ ref('stg_matched_nomenclature_by_document__check_positions') }}
),

nomenclature_by_name as (
    select * from {{ ref('stg_matched_nomenclature_by_name__check_positions') }}
)

select
    p.*,
    coalesce(
        n_doc.name_dwh,
        n_name.name_dwh,
        p.item_name_1030
    ) as item_name_1030_corrected,
    coalesce(
        n_doc.product_key,
        n_name.product_key
    ) as product_key_from_dwh
from positions p

left join nomenclature_by_document n_doc
    on p.item_name_1030 = n_doc.name_ofd
   and p.kkt_reg_number_1037 = n_doc.kkt_reg_number_1037
   and p.fpd_1077 = n_doc.fpd_1077

left join nomenclature_by_name n_name
    on p.item_name_1030 = n_name.name_ofd

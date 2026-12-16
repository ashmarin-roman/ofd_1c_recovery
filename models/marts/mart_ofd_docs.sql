-- models/marts/mart_ofd_docs.sql
{{ config(
    materialized='table',
    schema='mart',
    alias='mart_ofd_docs',
    tags=['mart', 'ofd']
) }}

-- Документы ОФД с результатом сопоставления с DWH (единая точка истины)
select *
from {{ ref('int_ofd_with_matched__ofd_cat') }}
-- models/raw/create_matched_docs.sql
{{ config(
    materialized='table',
    schema='raw',
    alias='matched_docs_raw',
    tags=['ddl'],
    enabled=false
) }}

select
    cast(null as varchar) as source_name,
    cast(null as varchar) as kkt_reg_number_1037,
    cast(null as bigint) as fpd_1077,
    cast(null as varchar) as category_for_dwh,
    cast(null as varchar) as doc_number,
    cast(null as integer) as full_match
where 1 = 0
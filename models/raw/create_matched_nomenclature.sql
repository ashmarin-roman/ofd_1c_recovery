-- models/raw/create_matched_nomenclature.sql
{{ config(
    materialized='table',
    schema='raw',
    alias='matched_nomenclature',
    tags=['ddl'],
    enabled=false
) }}

select
    cast(null as varchar) as source_name,
    cast(null as varchar) as product_key,
    cast(null as varchar) as article,
    cast(null as varchar) as name_dwh,
    cast(null as varchar) as name_ofd,
    cast(null as boolean) as match_by_document,
    cast(null as varchar) as kkt_reg_number_1037,
    cast(null as bigint)  as fpd_1077
where 1 = 0
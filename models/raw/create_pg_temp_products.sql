{{ config(
    materialized='table',
    schema='raw',
    alias='pg_temp_products',
    tags=['ddl'],
    enabled=false
) }}

select
    cast(null as text)      as product_key,
    cast(null as text)      as brand_name,
    cast(null as text)      as analysis_group,
    cast(null as text)      as product_type,
    cast(null as text)      as volume,
    cast(null as text)      as product_name,
    cast(null as text)      as article,
    cast(null as boolean)   as mark_delete,
    cast(null as integer)   as price_basic,
    cast(null as integer)   as price_retail,
    cast(null as text)      as error_price,
    cast(null as integer)   as percent_for_site,
    cast(null as integer)   as price_basic_site,
    cast(null as integer)   as warehouse_stocks,
    cast(null as text)      as "ЗП_Касса_Основной",
    cast(null as text)      as "ЗП_Масло_Основной",
    cast(null as text)      as "ЗП_Аксессуары_Основной",
    cast(null as text)      as up_group_1,
    cast(null as text)      as up_group_2,
    cast(null as text)      as new_analysis_group,
    cast(null as boolean)   as analysis_group_error,
    cast(null as text)      as sha1
where 1 = 0
-- models/marts/mart_ofd_items_agg.sql
{{ config(
    materialized='table',
    schema='mart',
    alias='mart_ofd_items_agg',
    tags=['mart', 'ofd']
) }}

-- Позиции ОФД, агрегированные по чеку + номенклатуре (для сверки)
select
    datetime_1012::date as date,
    kkt_reg_number_1037,
    fpd_1077,
    item_name_1030,
    full_match,
    product_key_from_dwh,
    sum(summ_sale_item)                    as summ_sale_item,
    sum(item_quantity_1023)                as item_quantity_1023,
    sum(coalesce(cash_sum_1031, 0))        as cash_sum_1031,
    sum(coalesce(cashless_sum_1081, 0))    as cashless_sum_1081
from {{ ref('mart_ofd_items') }}
group by
    datetime_1012::date,
    kkt_reg_number_1037,
    fpd_1077,
    item_name_1030,
    product_key_from_dwh,
    full_match
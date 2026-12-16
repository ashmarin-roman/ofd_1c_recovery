-- models/intermediate/check_positions/int_ofd_checks_agg__check_positions.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_ofd_checks_agg__check_positions',
    tags=['check_positions', 'intermediate']
) }}

-- Группировка позиций чеков: сумма по строкам + проверка совпадения с суммой чека
with positions as (
    select * from {{ ref('stg_ofd_check_positions__check_positions') }}
)

select
    source_name,
    fpd_1077,
    shift_number_1038,
    datetime_1012,
    doc_type_payment_sign_1054,
    payment_method_sign_1214,
    buyer_contact_1008,
    cash_sum_1031,
    cashless_sum_1081,
    sum(item_cost_1043) as item_cost_sum,
    cash_sum_1031 + cashless_sum_1081 as check_sum,
    case
        when (cash_sum_1031 + cashless_sum_1081) = sum(item_cost_1043) then 1
        else 0
    end as sum_match
from positions
group by
    source_name,
    fpd_1077,
    shift_number_1038,
    datetime_1012,
    doc_type_payment_sign_1054,
    payment_method_sign_1214,
    buyer_contact_1008,
    cash_sum_1031,
    cashless_sum_1081
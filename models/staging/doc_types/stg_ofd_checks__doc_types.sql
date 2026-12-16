-- models/staging/stg_ofd_checks.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_ofd_checks__doc_types',
    tags=['doc_types', 'staging', 'ofd']
) }}

select
    inn,
    kkt_reg_number_1037,
    shift_number_1038,
    cashier_1021,
    cashier_inn_1203,
    check_number_in_shift_1042,
    fd_number_1040,
    fpd_1077,
    datetime_1012,
    -- чистим признак расчёта
    replace(replace(doc_type_payment_sign_1054, 'Кассовый чек. ', ''), '.', '') as doc_type_payment_sign_1054,
    tax_system_1055,
    corrected_calc_date_1178,
    sum_without_vat_1105,
    vat_10_1103,
    vat_20_1102,
    vat_5,
    vat_5_105,
    vat_22,
    vat_22_122,
    total_sum_1020,
    cash_sum_1031,
    cashless_sum_1081,
    prepayment_sum_1215,
    postpayment_sum_1216,
    prepayment_100,
    partial_prepayment,
    advance,
    full_payment,
    partial_payment_and_credit,
    transfer_on_credit,
    credit_payment,
    buyer_contact_1008
from {{ source('raw', 'ofd_checks') }}
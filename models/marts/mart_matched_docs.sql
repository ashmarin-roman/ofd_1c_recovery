-- models/marts/mart_matched_docs.sql
{{ config(
    materialized='table',
    schema='mart',
    alias='mart_matched_docs',
    tags=['mart', 'matched']
) }}

-- Сопоставленные документы: все поля из ОФД + все поля из DWH
-- Источник сопоставления: stg.matched_docs

with matched as (
    select *
    from {{ ref('stg_matched_docs') }}
    where full_match = 1   -- только полные совпадения
),

ofd as (
    select 
        kkt_reg_number_1037 as ofd_kkt_reg_number_1037,
        fpd_1077 as ofd_fpd_1077,
        inn as ofd_inn,
        shift_number_1038 as ofd_shift_number_1038,
        cashier_1021 as ofd_cashier_1021,
        check_number_in_shift_1042 as ofd_check_number_in_shift_1042,
        fd_number_1040 as ofd_fd_number_1040,
        doc_type_payment_sign_1054 as ofd_doc_type_payment_sign_1054,
        tax_system_1055 as ofd_tax_system_1055,
        corrected_calc_date_1178 as ofd_corrected_calc_date_1178,
        sum_without_vat_1105 as ofd_sum_without_vat_1105,
        vat_10_1103 as ofd_vat_10_1103,
        vat_20_1102 as ofd_vat_20_1102,
        vat_5 as ofd_vat_5,
        vat_5_105 as ofd_vat_5_105,
        vat_22 as ofd_vat_22,
        vat_22_122 as ofd_vat_22_122,
        total_sum_1020 as ofd_total_sum_1020,
        cash_sum_1031 as ofd_cash_sum_1031,
        cashless_sum_1081 as ofd_cashless_sum_1081,
        prepayment_sum_1215 as ofd_prepayment_sum_1215,
        postpayment_sum_1216 as ofd_postpayment_sum_1216,
        prepayment_100 as ofd_prepayment_100,
        partial_prepayment as ofd_partial_prepayment,
        advance as ofd_advance,
        full_payment as ofd_full_payment,
        partial_payment_and_credit as ofd_partial_payment_and_credit,
        transfer_on_credit as ofd_transfer_on_credit,
        credit_payment as ofd_credit_payment,
        buyer_contact_1008 as ofd_buyer_contact_1008,
        dokument_osnovanie_tip as ofd_dokument_osnovanie_tip,
        dokument_osnovanie as ofd_dokument_osnovanie,
        tiprascheta_1c as ofd_tiprascheta_1c,
        tip_rascheta as ofd_tip_rascheta,
        datetime_corrected as ofd_datetime,
        kategoriya_1c as ofd_kategoriya_1c,
        gruppa_sopostavleniya as ofd_gruppa_sopostavleniya,
        kategoriya_dlya_dwh as ofd_kategoriya_dlya_dwh
    from {{ ref('mart_ofd_docs') }}
),

sales as (
    select
        doc_number as sales_doc_number, 
        doc_name as sales_doc_name,
        partner_key as sales_partner_key,
        is_return_text as sales_is_return_text,
        type_doc_sale as sales_type_doc_sale,
        organization as sales_organization,
        summ_sale as sales_summ_sale
    from {{ ref('mart_sales_docs') }}
)

select
    -- Ключи сопоставления
    m.source_name,
    m.kkt_reg_number_1037,
    m.fpd_1077,
    m.doc_number,
    m.category_for_dwh,
    m.full_match,

    -- Все поля из ОФД (кроме ключей, чтобы не дублировать)
    ofd.*,

    -- Все поля из DWH (кроме ключей)
    sales.*

from matched m

left join ofd
    on  m.kkt_reg_number_1037 = ofd.ofd_kkt_reg_number_1037
    and m.fpd_1077            = ofd.ofd_fpd_1077

left join sales
    on  m.doc_number = sales.sales_doc_number
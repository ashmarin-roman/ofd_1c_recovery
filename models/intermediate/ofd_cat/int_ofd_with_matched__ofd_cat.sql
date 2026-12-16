-- models/intermediate/cat/int_ofd_with_matched__ofd_cat.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_ofd_with_matched__ofd_cat',
    tags=['cat', 'intermediate']
) }}

-- из_ОФД_с_документами: join к matched_docs по ККТ + ФПД
with ofd as (
    select * from {{ ref('int_ofd_with_1c_2_category__doc_types') }}
),

matched as (
    select * from {{ ref('stg_matched_docs') }}
)

select
    o.inn,
    o.kkt_reg_number_1037,
    o.shift_number_1038,
    o.cashier_1021,
    o.cashier_inn_1203,
    o.check_number_in_shift_1042,
    o.fd_number_1040,
    o.fpd_1077,
    o.datetime_1012,
    o.doc_type_payment_sign_1054,
    o.tax_system_1055,
    o.corrected_calc_date_1178,
    o.sum_without_vat_1105,
    o.vat_10_1103,
    o.vat_20_1102,
    o.vat_5,
    o.vat_5_105,
    o.vat_22,
    o.vat_22_122,
    o.total_sum_1020,
    o.cash_sum_1031,
    o.cashless_sum_1081,
    o.prepayment_sum_1215,
    o.postpayment_sum_1216,
    o.prepayment_100,
    o.partial_prepayment,
    o.advance,
    o.full_payment,
    o.partial_payment_and_credit,
    o.transfer_on_credit,
    o.credit_payment,
    o.buyer_contact_1008,
    o.dokument_osnovanie_tip,
    o.dokument_osnovanie,
    o.tiprascheta_1c,
    o.doc_number,
    o.median_offset_min,
    o.tip_rascheta,
    o.datetime_corrected,
    o.kategoriya_1c,
    o.gruppa_sopostavleniya,
    o.v_dvizhenii_deneg,
    o.v_dvizhenii_tovarov,
    coalesce(m.category_for_dwh, o.kategoriya_dlya_dwh) as kategoriya_dlya_dwh,
    o.sovpadenie_tipa_dokumenta,
    m.category_for_dwh,
    m.doc_number as doc_number_sales, 
    coalesce(m.full_match, '0') as full_match
from ofd o
left join matched m
    on o.kkt_reg_number_1037 = m.kkt_reg_number_1037
   and o.fpd_1077 = m.fpd_1077
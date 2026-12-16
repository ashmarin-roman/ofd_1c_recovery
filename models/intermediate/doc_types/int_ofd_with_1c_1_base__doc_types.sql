-- models/intermediate/doc_types/int_ofd_with_1c_1_base__doc_types.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_ofd_with_1c_1_base__doc_types',
    tags=['doc_types', 'intermediate']
) }}

-- Базовый слой: ОФД + данные из 1С + сдвиг времени + ТипРасчета
with ofd as (
    select * from {{ ref('stg_ofd_checks__doc_types') }}
),

c1 as (
    select * from {{ ref('stg_fisc_ops_1c__doc_types') }}
),

-- Справочник медианного отклонения времени по ККТ
time_offset as (
    select * from {{ ref('tab_kkt_time_offset') }}
),

-- Join к 1С по 4 ключам + подтягивание сдвига времени
joined as (
    select
        o.*,
        c.dokument_osnovanie_tip,
        c.dokument_osnovanie,
        c.tip_rascheta as tiprascheta_1c,
        c.doc_number,
        coalesce(t.median_offset_min, 0) as median_offset_min
    from ofd o
    left join c1 c
        on o.kkt_reg_number_1037 = c.kkt_reg_number_1037
       and o.shift_number_1038 = c.shift_number_1038
       and o.fd_number_1040 = c.fd_number_1040
       and o.fpd_1077 = c.fpd_1077
    left join time_offset t
        on o.kkt_reg_number_1037 = t.kkt_reg_number
)

select
    *,
    -- ТипРасчета: приоритет по суммам оплаты (как в PowerQuery)
    case
        when abs(coalesce(full_payment, 0)) > 0.01 then 'Полный расчет'
        when abs(coalesce(prepayment_100, 0)) > 0.01 then 'Предоплата 100%'
        when abs(coalesce(partial_prepayment, 0)) > 0.01 then 'Частичная предоплата'
        when abs(coalesce(advance, 0)) > 0.01 then 'Аванс'
        when abs(coalesce(transfer_on_credit, 0)) > 0.01 then 'Передача в кредит'
        when abs(coalesce(partial_payment_and_credit, 0)) > 0.01 then 'Частичный расчет и кредит'
        else 'Не определён'
    end as tip_rascheta,
    -- Скорректированная дата/время с учётом медианного отклонения ККТ
    datetime_1012 + (median_offset_min || ' minutes')::interval as datetime_corrected
from joined
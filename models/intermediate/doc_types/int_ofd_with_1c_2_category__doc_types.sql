-- models/intermediate/doc_types/int_ofd_with_1c_2_category__doc_types.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_ofd_with_1c_2_category__doc_types',
    tags=['doc_types', 'intermediate']
) }}

-- Категоризация: Категория1С, ГруппаСопоставления, флаги, КатегорияДляDWH, Совпадение
with base as (
    select * from {{ ref('int_ofd_with_1c_1_base__doc_types') }}
),

with_kategoriya as (
    select
        *,
        -- Категория1С
        case
            when doc_type_payment_sign_1054 like '%Приход%' 
                 and doc_type_payment_sign_1054 not like '%Возврат%'
                 and tip_rascheta = 'Аванс' then 'РеализацияПодарочныхСертификатов'
            when doc_type_payment_sign_1054 like '%Приход%' 
                 and doc_type_payment_sign_1054 not like '%Возврат%'
                 and tip_rascheta = 'Полный расчет'
                 and abs(coalesce(prepayment_sum_1215, 0)) > 0.01
                 and abs(coalesce(cash_sum_1031, 0)) <= 0.01
                 and abs(coalesce(cashless_sum_1081, 0)) <= 0.01 then 'РеализацияТоваровУслуг'
            when doc_type_payment_sign_1054 like '%Приход%' 
                 and doc_type_payment_sign_1054 not like '%Возврат%'
                 and tip_rascheta = 'Полный расчет'
                 and (abs(coalesce(cash_sum_1031, 0)) > 0.01 or abs(coalesce(cashless_sum_1081, 0)) > 0.01) then 'ЧекККМ'
            when doc_type_payment_sign_1054 like '%Приход%' 
                 and doc_type_payment_sign_1054 not like '%Возврат%'
                 and tip_rascheta in ('Предоплата 100%', 'Частичная предоплата')
                 and abs(coalesce(cash_sum_1031, 0)) > 0.01
                 and abs(coalesce(cashless_sum_1081, 0)) <= 0.01 then 'ПриходныйКассовыйОрдер'
            when doc_type_payment_sign_1054 like '%Приход%' 
                 and doc_type_payment_sign_1054 not like '%Возврат%'
                 and tip_rascheta in ('Предоплата 100%', 'Частичная предоплата')
                 and abs(coalesce(cashless_sum_1081, 0)) > 0.01
                 and abs(coalesce(cash_sum_1031, 0)) <= 0.01 then 'ОперацияПоПлатежнойКарте'
            when doc_type_payment_sign_1054 like '%Возврат%'
                 and tip_rascheta <> 'Полный расчет'
                 and abs(coalesce(cash_sum_1031, 0)) > 0.01
                 and abs(coalesce(cashless_sum_1081, 0)) <= 0.01 then 'РасходныйКассовыйОрдер'
            when doc_type_payment_sign_1054 like '%Возврат%'
                 and tip_rascheta <> 'Полный расчет'
                 and abs(coalesce(cashless_sum_1081, 0)) > 0.01
                 and abs(coalesce(cash_sum_1031, 0)) <= 0.01 then 'ОперацияПоПлатежнойКарте'
            else 'Не определён'
        end as kategoriya_1c
    from base
),

with_gruppa as (
    select
        *,
        -- ГруппаСопоставления
        case
            when kategoriya_1c in ('ПриходныйКассовыйОрдер', 'РеализацияПодарочныхСертификатов')
                 or (kategoriya_1c = 'ОперацияПоПлатежнойКарте' and doc_type_payment_sign_1054 not like '%Возврат%') then 'Деньги приход'
            when kategoriya_1c = 'РасходныйКассовыйОрдер'
                 or (kategoriya_1c = 'ОперацияПоПлатежнойКарте' and doc_type_payment_sign_1054 like '%Возврат%') then 'Деньги расход'
            when kategoriya_1c in ('ЧекККМ', 'ЧекККМВозврат', 'РеализацияТоваровУслуг') then 'Товары'
            when doc_type_payment_sign_1054 like '%Приход%' and doc_type_payment_sign_1054 not like '%Возврат%' then 'Не определён - приход'
            when doc_type_payment_sign_1054 like '%Возврат%' then 'Не определён - расход'
            else 'Не определён'
        end as gruppa_sopostavleniya
    from with_kategoriya
)

select
    *,
    -- Флаги
    case
        when gruppa_sopostavleniya like '%Деньги%' or gruppa_sopostavleniya like '%Не определён -%' then true
        else false
    end as v_dvizhenii_deneg,
    case
        when gruppa_sopostavleniya in ('Товары', 'Деньги расход', 'Не определён - расход') then true
        else false
    end as v_dvizhenii_tovarov,
    -- КатегорияДляDWH
    case
        when gruppa_sopostavleniya in ('Деньги расход', 'Не определён - расход') then 'ВозвратТоваровОтКлиента'
        else kategoriya_1c
    end as kategoriya_dlya_dwh,
    -- Совпадение типа документа
    case
        when dokument_osnovanie_tip is null then 'без проверки'
        when dokument_osnovanie_tip = kategoriya_1c then 'совпало'
        else 'ошибка'
    end as sovpadenie_tipa_dokumenta
from with_gruppa
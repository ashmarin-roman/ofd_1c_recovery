-- models/intermediate/sales/int_sales__sales.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_sales__sales',
    tags=['sales', 'intermediate']
) }}

-- Продажи: join к сотрудникам и номенклатуре + корректировка type_doc_sale
with sales as (
    select * from {{ ref('stg_temp_sales__sales') }}
),

sellers as (
    select * from {{ ref('stg_sellers__sales') }}
),

nomenclature as (
    select * from {{ ref('stg_nomenclature__sales') }}
),

joined as (
    select
        s.*,
        sel.seller_name,
        sel.seller_motivation,
        sel.division_name,
        n.product_uid_old_dwh,
        n.product_article,
        n.product_name,
        n.analysis_group
    from sales s
    left join sellers sel
        on s.seller_key = sel.seller_key
    left join nomenclature n
        on s.product_key = n.product_key
)

select
    date,
    doc_name,
    is_return_text,
    case
        when is_return_text = 'Возврат' then 'ВозвратТоваровОтКлиента'
        when is_return_text = 'Отмена продажи' then 'ЧекККМВозврат'
        when type_doc_sale = 'чек ККМ' then 'ЧекККМ'
        when type_doc_sale = 'заказ' then 'РеализацияТоваровУслуг'
        else type_doc_sale
    end as type_doc_sale_corrected,
    organization,
    division_name,
    partner_key,
    seller_key,
    seller_name,
    seller_motivation,
    product_key,
    product_article,
    product_name,
    analysis_group,
    product_count,
    summ_sale as summ_sale_item,
    product_uid_old_dwh
from joined
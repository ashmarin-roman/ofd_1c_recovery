-- models/intermediate/ofd_cat/int_partner_buyer_contact_docs.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_partner_buyer_contact_docs',
    tags=['int', 'ofd_cat', 'clients']
) }}

-- Детализация до документа: partner_key + buyer_contact_1008
-- по полностью сопоставленным документам

with matched as (
    select
        kkt_reg_number_1037,
        fpd_1077,
        doc_number,
        category_for_dwh,
        full_match
    from {{ ref('mart_matched_docs') }}
    where full_match = 1
),

ofd as (
    select
        kkt_reg_number_1037,
        fpd_1077,
        buyer_contact_1008,
        datetime_corrected as ofd_datetime
    from {{ ref('mart_ofd_docs') }}
),

sales as (
    select
        doc_number,
        partner_key,
        doc_name
    from {{ ref('mart_sales_docs') }}
)

select
    m.kkt_reg_number_1037,
    m.fpd_1077,
    m.doc_number,
    m.category_for_dwh,
    s.partner_key,
    o.buyer_contact_1008,
    s.doc_name,
    o.ofd_datetime
from matched m
inner join ofd o
    on  m.kkt_reg_number_1037 = o.kkt_reg_number_1037
    and m.fpd_1077            = o.fpd_1077
inner join sales s
    on  m.doc_number = s.doc_number
where o.buyer_contact_1008 is not null
  and s.partner_key is not null
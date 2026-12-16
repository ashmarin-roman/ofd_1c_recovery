-- models/intermediate/ofd_cat/int_partner_buyer_contact_pairs.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_partner_buyer_contact_pairs',
    tags=['int', 'ofd_cat', 'clients']
) }}

-- Уникальные пары partner_key + buyer_contact_1008
-- (агрегат по детальной модели)

select
    partner_key,
    buyer_contact_1008,
    count(*) as docs_count
from {{ ref('int_partner_buyer_contact_docs') }}
group by
    partner_key,
    buyer_contact_1008
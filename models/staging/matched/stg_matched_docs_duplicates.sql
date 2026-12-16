-- models/staging/matched/stg_matched_docs_duplicates.sql
{{ config(
    materialized='table',
    schema='stg',
    alias='stg_matched_docs_duplicates',
    tags=['stg', 'matched', 'debug']
) }}

with source as (
    select * from {{ source('raw', 'matched_docs_raw') }}
),

duplicates as (
    select 
        fpd_1077::varchar as key_value, 
        'fpd_1077' as key_name, 
        count(*) as cnt
    from source
    group by fpd_1077
    having count(*) > 1

    union all

    select 
        doc_number::varchar as key_value, 
        'doc_number' as key_name, 
        count(*) as cnt
    from source
    group by doc_number
    having count(*) > 1
)

select
    s.*,
    d.key_name,
    d.cnt
from source s
inner join duplicates d
    on s.fpd_1077::varchar = d.key_value
    or s.doc_number::varchar = d.key_value
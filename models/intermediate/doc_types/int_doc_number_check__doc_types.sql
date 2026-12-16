-- models/intermediate/doc_types/int_doc_number_check__doc_types.sql
{{ config(
    materialized='table',
    schema='int',
    alias='int_doc_number_check__doc_types',
    tags=['doc_types', 'intermediate']
) }}

with keys as (
    select distinct
        kkt_reg_number_1037,
        shift_number_1038,
        fd_number_1040,
        fpd_1077
    from {{ ref('stg_ofd_checks__doc_types') }}

    union

    select distinct
        kkt_reg_number_1037,
        shift_number_1038,
        fd_number_1040,
        fpd_1077
    from {{ ref('stg_fisc_ops_1c__doc_types') }}
),

ofd_sums as (
    select
        kkt_reg_number_1037,
        shift_number_1038,
        fd_number_1040,
        fpd_1077,
        abs(total_sum_1020) as ofd_sum
    from {{ ref('stg_ofd_checks__doc_types') }}
),

c1_sums as (
    select
        kkt_reg_number_1037,
        shift_number_1038,
        fd_number_1040,
        fpd_1077,
        summa as c1_sum
    from {{ ref('stg_fisc_ops_1c__doc_types') }}
)

select
    k.kkt_reg_number_1037,
    k.shift_number_1038,
    k.fd_number_1040,
    k.fpd_1077,
    o.ofd_sum,
    c.c1_sum,
    case
        when o.ofd_sum = 0 then 2          -- нет суммы
        when o.ofd_sum = c.c1_sum then 1   -- совпало
        else 0                             -- не совпало
    end as sum_match
from keys k
left join ofd_sums o
    on k.kkt_reg_number_1037 = o.kkt_reg_number_1037
   and k.shift_number_1038 = o.shift_number_1038
   and k.fd_number_1040 = o.fd_number_1040
   and k.fpd_1077 = o.fpd_1077
left join c1_sums c
    on k.kkt_reg_number_1037 = c.kkt_reg_number_1037
   and k.shift_number_1038 = c.shift_number_1038
   and k.fd_number_1040 = c.fd_number_1040
   and k.fpd_1077 = c.fpd_1077
{{ config(
    materialized='table',
    schema='raw',
    alias='cl_bronze_ext_dim_05_user_1c',
    tags=['ddl'],
    enabled=false
) }}

select
    cast(null as varchar)   as user_1c_name,
    cast(null as varchar)   as employee_name,
    cast(null as varchar)   as employee_motivation,
    cast(null as varchar)   as division_name,
    cast(null as varchar)   as user_1c_comment,
    cast(null as boolean)   as is_no_active,
    cast(null as boolean)   as is_deleted,
    cast(null as uuid)      as user_1c_uid,
    cast(null as timestamp) as exported_at,
    cast(null as boolean)   as "Sluzhebnyy",
    cast(null as boolean)   as "Podgotovlen",
    cast(null as uuid)      as "IdentifikatorPolzovatelyaIB",
    cast(null as uuid)      as "IdentifikatorPolzovatelyaServisa"
where 1 = 0
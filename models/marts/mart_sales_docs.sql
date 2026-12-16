-- models/marts/mart_sales_docs.sql
{{ config(
    materialized='table',
    schema='mart',
    alias='mart_sales_docs',
    tags=['mart', 'sales']
) }}

-- Документы продаж DWH (единая точка истины)
select *
from {{ ref('int_sales_docs__sales') }}
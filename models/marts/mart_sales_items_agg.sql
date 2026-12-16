-- mart_sales_items_agg.sql
select
    date,
    doc_name,
    product_key,
    product_article,
    product_name,
    organization,
    full_match,
    sum(product_count) as product_count,
    sum(summ_sale_item) as summ_sale_item
from {{ ref('mart_sales_items') }}
group by
    date,
    doc_name,
    product_key,
    product_article,
    product_name,
    organization,
    full_match
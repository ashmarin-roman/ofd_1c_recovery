{{
  config(
    materialized='table',
    schema='raw',
    alias='ref_vat_rates',
    tags=['ddl'],
    enabled=false
  )
}}

/*
  Справочник ставок НДС (выгрузка из 1С через консоль запросов).
  Источник: Excel НДС_UID-*.xlsx
  Назначение: маппинг текстового представления ставки / процента → UID для загрузки документов (ЧекККМ и др.)
  Загрузка данных: notebook (if_exists='replace' или append с ключом vat_uid)
  Объём: ~18 строк
*/

-- Колонки сохраняем в исходном виде (уже ASCII)
select
    cast(null as text)    as vat_name,      -- Наименование ставки (Без НДС, 22%, 20/120 и т.д.)
    cast(null as text)    as vat_percent,  -- Процент (может быть NULL)
    cast(null as uuid)    as vat_uid        -- UID справочника СтавкиНДС
where 1 = 0
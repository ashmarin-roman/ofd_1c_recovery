{{
  config(
    materialized='table',
    schema='raw',
    alias='ref_nomenclature',
    tags=['ddl'],
    enabled=false
  )
}}

/*
  Справочник номенклатуры (выгрузка из 1С через консоль запросов).
  Источник: Excel Номенклатура_UID-*.xlsx
  Назначение: маппинг кода номенклатуры (product_key / Code) → UID (CatalogRef.Номенклатура)
  Загрузка данных: notebook (if_exists='replace')
  Объём: ~204 173 строки

  После первичного создания таблицы вручную поставить enabled=false
*/

select
    cast(null as text)   as product_key,   -- Код номенклатуры (product_key / Code)
    cast(null as uuid)   as product_uid    -- UID элемента справочника Номенклатура
where 1 = 0

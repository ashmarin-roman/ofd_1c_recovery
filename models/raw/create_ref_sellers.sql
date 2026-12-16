{{
  config(
    materialized='table',
    schema='raw',
    alias='ref_sellers',
    tags=['ddl'],
    enabled=false
  )
}}

/*
  Справочник пользователей/продавцов (выгрузка из 1С через консоль запросов).
  Источник: Excel Пользователи_UID-*.xlsx
  Назначение: маппинг наименования → UID учётной записи пользователя (CatalogRef.Пользователи)
  Дополнительно: ФИО и UID физического лица (для справки).
  Особенность: одно физическое лицо может иметь несколько учётных записей.
  Дедупликация и выбор нужной записи — на этапе stg (по seller_account_name).

  Загрузка данных: notebook (if_exists='replace')
  Объём: ~554 строки

  После первичного создания таблицы вручную поставить enabled=false
*/

select
    cast(null as text)   as seller_account_name,   -- Наименование учётной записи
    cast(null as uuid)   as seller_account_uid,    -- UID учётной записи (CatalogRef.Пользователи)
    cast(null as text)   as seller_person_name,    -- ФИО физического лица (доп.)
    cast(null as uuid)   as seller_person_uid      -- UID физического лица (доп.)
where 1 = 0

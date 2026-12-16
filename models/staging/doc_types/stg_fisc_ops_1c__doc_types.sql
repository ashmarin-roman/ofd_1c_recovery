-- models/staging/doc_types/stg_fisc_ops_1c__doc_types.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_fisc_ops_1c__doc_types',
    tags=['doc_types', 'staging', '1c']
) }}

select
    "Data" as data,
    "Organizatsiya" as organizatsiya,
    "RegistratsionnyyNomerKKT" as kkt_reg_number_1037,
    replace("DokumentOsnovanieTip", 'Документ.', '') as dokument_osnovanie_tip,
    "DokumentOsnovanie" as dokument_osnovanie,
    "TipRascheta" as tip_rascheta,
    "NomerSmenyKKM" as shift_number_1038,
    "NomerCHekaKKM" as fd_number_1040,
    "FiskalnyyPriznak" as fpd_1077,
    "Summa" as summa,
    doc_number
from {{ ref('stg_fisc_ops_1c__source') }}
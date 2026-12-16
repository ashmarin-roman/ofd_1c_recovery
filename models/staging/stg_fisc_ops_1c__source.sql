-- models/staging/stg_fisc_ops_1c__source.sql
{{ config(
    materialized='view',
    schema='stg',
    alias='stg_fisc_ops_1c__source',
    tags=['staging', '1c', 'fisc']
) }}

select
    "DokumentOsnovanie",
    "Data",
    "Organizatsiya",
    "TorgovyyObekt",
    "TipDokumenta",
    "TipRascheta",
    "NomerCHekaKKM",
    "NomerSmenyKKM",
    "FiskalnyyPriznak",
    "Summa",
    "OplataNalichnye",
    "OplataElektronno",
    "OplataPostoplata",
    "OplataPredoplata",
    "OplataVstrechnoePredostavlenie",
    "AdresSaytaProverki",
    "ZavodskoyNomerFN",
    "RegistratsionnyyNomerKKT",
    "DopolnitelnyyRekvizit",
    "KorrektiruemyyDokument",
    "SubektPersonalnykhDannykh",
    "EdinyyCHek",
    "IdentifikatorOplatyPlatezhnoySistemy",
    "TipPlatezhnoySistemy",
    "DokumentOsnovanieTip",
    doc_number
from {{ source('raw', 'cl_bronze_test_ext_rs_01_FiskalnyeOperatsii') }}
where to_char(parts, 'YYYYMM')::int in (202609, 202610)
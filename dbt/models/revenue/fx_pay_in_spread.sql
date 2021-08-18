{{ config(
    materialized = "table",
    schema = "revenue"
) }}

select 'fxPayinSpread' as type, 400 as amount_usd

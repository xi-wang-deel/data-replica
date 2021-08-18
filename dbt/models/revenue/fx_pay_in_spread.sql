{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

select 'fxPayinSpread' as type, 400 as amount_usd

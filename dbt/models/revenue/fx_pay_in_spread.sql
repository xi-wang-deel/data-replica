{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

select 'fxPayinSpread' as type, 800 as amount_usd
{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

select 'fxPayinSpread' as type, 900 as amount_usd
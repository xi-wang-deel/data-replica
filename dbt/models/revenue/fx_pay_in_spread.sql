{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

select 'fxPayinSpread' as type, 500 as amount_usd
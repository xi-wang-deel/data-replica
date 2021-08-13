{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

select 'fxPayoutSpread' as type, 200 as amount_usd
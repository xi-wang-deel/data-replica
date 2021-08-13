{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

select 'saas_fees' as type, 300 as amount_usd
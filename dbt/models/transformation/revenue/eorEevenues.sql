{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

select 'eor_revenues' as type, 100 as amount_usd
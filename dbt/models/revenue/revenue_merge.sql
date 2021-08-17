{{config({
    "materialized": "table",
    "database": "analytics",
    "schema": "revenue"
  })
}}

WITH revenue_union AS (
    SELECT * FROM {{ref('saas_fees')}}
    UNION ALL
    SELECT * FROM {{ref('eor_revenues')}}
    UNION ALL
    SELECT * FROM {{ref('fx_payout_spread')}}
     UNION ALL
    SELECT * FROM {{ref('fxPayinSpread')}}
)

SELECT *
FROM revenue_union



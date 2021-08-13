{{config({
    "materialized": "table",
    "database": "analytics",
    "schema": "revenue"
  })
}}

WITH revenue_union AS (
    SELECT * FROM {{ref('saas_fees')}}
    UNION ALL
    SELECT * FROM {{ref('eorEevenues')}}
    UNION ALL
    SELECT * FROM {{ref('fxPayoutSpread')}}
)

SELECT *
FROM revenue_union



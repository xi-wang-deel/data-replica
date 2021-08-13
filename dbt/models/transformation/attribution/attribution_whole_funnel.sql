{{config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
  })
}}

WITH unioned AS(
    SELECT *
    FROM {{ref('attribution_uniques')}}
    UNION ALL
    SELECT *
    FROM {{ref('attribution_demo_booked')}}
    UNION ALL
    SELECT *
    FROM {{ref('attribution_demo_completed')}}
    UNION ALL
    SELECT *
    FROM {{ref('attribution_sqo')}}
    UNION ALL
    SELECT *
    FROM {{ref('attribution_closed')}}
)

SELECT *
FROM unioned
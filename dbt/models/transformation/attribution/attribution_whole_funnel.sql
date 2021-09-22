{{config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
  })
}}

WITH unioned AS(
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_uniques' as category
    FROM {{ref('attribution_uniques')}}
    GROUP BY 1,2,3
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_booked' as category
    FROM {{ref('attribution_demo_booked')}}
    GROUP BY 1,2,3
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_completed' as category
    FROM {{ref('attribution_demo_completed')}}
    GROUP BY 1,2,3
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_sqo' as category
    FROM {{ref('attribution_sqo')}}
    GROUP BY 1,2,3
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_closed_won' as category
    FROM {{ref('attribution_closed')}}
    GROUP BY 1,2,3
)

SELECT *
FROM unioned
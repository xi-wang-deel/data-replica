{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

WITH channels_per_user AS(
    SELECT *
    --FROM TRANSFORMATION.DBT_HEAP.CHANNELS_PER_USER
    FROM {{ref('channels_per_user')}}
),

unioned AS(
    SELECT
        HEAP_USER_ID,
        TIME_FIRST_TOUCH,
        CHANNEL_FIRST_TOUCH,
        CAMPAIGN_FIRST_TOUCH,
        AD_FIRST_TOUCH
    FROM CHANNELS_PER_USER
    UNION ALL
    SELECT
        HEAP_USER_ID,
        TIME_LAST_TOUCH,
        CHANNEL_LAST_TOUCH,
        CAMPAIGN_LAST_TOUCH,
        AD_LAST_TOUCH
    FROM CHANNELS_PER_USER),

cleaned AS(
    SELECT
        HEAP_USER_ID,
        TIME_FIRST_TOUCH as period,
        CHANNEL_FIRST_TOUCH as channel,
        CAMPAIGN_FIRST_TOUCH as campaign,
        AD_FIRST_TOUCH as ad,
        0.5 as weight
    FROM unioned),

final AS(
    SELECT
    DATE_TRUNC('day',period) as period,
    channel,
    campaign,
    sum(weight) as occurences,
    'attribution_uniques' as category
    FROM cleaned
    GROUP BY 1,2,3
    ORDER BY 1 DESC
)

SELECT *
FROM final
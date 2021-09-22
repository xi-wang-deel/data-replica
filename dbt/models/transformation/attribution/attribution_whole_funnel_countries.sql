{{config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
  })
}}

WITH unioned AS(
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_uniques' as category
    FROM {{ref('attribution_uniques')}}
    GROUP BY 1,2,3,4
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_booked' as category
    FROM {{ref('attribution_demo_booked')}}
    GROUP BY 1,2,3,4
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_completed' as category
    FROM {{ref('attribution_demo_completed')}}
    GROUP BY 1,2,3,4
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_sqo' as category
    FROM {{ref('attribution_sqo')}}
    GROUP BY 1,2,3,4
    UNION ALL
    SELECT
        DATE_TRUNC('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_closed_won' as category
    FROM {{ref('attribution_closed')}}
    GROUP BY 1,2,3,4
)

    SELECT
        period,
        country,
        channel,
        CASE WHEN campaign = 'APAC-T1_Prosp_SC_GRP-FNC_Sml'
            THEN 'APAC-T1_Prosp_SC_HR-GRP-FNC_Sml'
            WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Lrg'
            THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Lrg'
            WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Med'
            THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Med'
            WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Mid'
            THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Mid'
            WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Sml'
            THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Sml'
            WHEN campaign = 'EMEA-T1_Prosp_TXT_HR-GRP-FNC_Sml'
            THEN 'EMEA-T1_Prosp_TXT_HR-GRP-SNR_Sml'
            ELSE campaign
        END AS campaign,
        SUM(CASE WHEN category = 'attribution_uniques' THEN occurences ELSE 0 END) AS attribution_uniques,
        SUM(CASE WHEN category = 'attribution_demo_booked' THEN occurences ELSE 0 END) AS attribution_demo_booked,
        SUM(CASE WHEN category = 'attribution_demo_completed' THEN occurences ELSE 0 END) AS attribution_demo_completed,
        SUM(CASE WHEN category = 'attribution_sqo' THEN occurences ELSE 0 END) AS attribution_sqo,
        SUM(CASE WHEN category = 'attribution_closed_won' THEN occurences ELSE 0 END) AS attribution_closed_won
    FROM unioned
    GROUP BY 1,2,3,4
    ORDER BY 1 DESC, 3,4
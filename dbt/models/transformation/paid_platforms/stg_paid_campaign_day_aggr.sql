{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

WITH linkedin AS (
    SELECT *
    FROM {{ref('stg_linkedin_campaign_day_aggr')}}
),

facebook AS (
    SELECT *
    FROM {{ref('stg_facebook_campaign_day_aggr')}}
),

google AS (
    SELECT *
    FROM {{ref('stg_google_campaign_day_aggr')}}
),

unioned AS (
    SELECT * FROM linkedin
    UNION ALL
    SELECT * FROM facebook
    UNION ALL
    SELECT * FROM google)

SELECT *
FROM unioned




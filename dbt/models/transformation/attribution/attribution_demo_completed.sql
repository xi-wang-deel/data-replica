{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

WITH stg_salesforce_heap AS(
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.STG_SALESFORCE_HEAP
    FROM {{ref('fact_inbound_leads')}}
),

all_together AS (
    SELECT *
    FROM stg_salesforce_heap
    WHERE
        SF_FIRST_DEMO_DATE IS NOT NULL AND
        SF_NO_SHOW_DATE IS NULL AND
        SF_FIRST_DEMO_DATE::timestamp <= current_timestamp
),

unioned AS(
    SELECT
        SF_EMAIL,
        SF_LEAD_CREATED_DATE,
        COUNTRY_FIRST_TOUCH,
        CHANNEL_FIRST_TOUCH,
        CAMPAIGN_FIRST_TOUCH,
        AD_FIRST_TOUCH
    FROM all_together
    UNION ALL
    SELECT
        SF_EMAIL,
        SF_LEAD_CREATED_DATE,
        COUNTRY_LAST_TOUCH,
        CHANNEL_LAST_TOUCH,
        CAMPAIGN_LAST_TOUCH,
        AD_LAST_TOUCH
    FROM all_together)

    SELECT
        SF_EMAIL,
        SF_LEAD_CREATED_DATE as period,
        COUNTRY_FIRST_TOUCH as country,
        CHANNEL_FIRST_TOUCH as channel,
        CAMPAIGN_FIRST_TOUCH as campaign,
        AD_FIRST_TOUCH as ad,
        0.5 as weight
    FROM unioned


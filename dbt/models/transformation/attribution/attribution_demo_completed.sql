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
        first_demo_date IS NOT NULL AND
        no_show_date IS NULL AND
        first_demo_date::timestamp <= current_timestamp
),

unioned AS(
    SELECT
        lead_email,
        lead_created_date,
        COUNTRY_FIRST_TOUCH,
        CHANNEL_FIRST_TOUCH,
        CAMPAIGN_FIRST_TOUCH,
        AD_FIRST_TOUCH
    FROM all_together
    UNION ALL
    SELECT
        lead_email,
        lead_created_date,
        COUNTRY_LAST_TOUCH,
        CHANNEL_LAST_TOUCH,
        CAMPAIGN_LAST_TOUCH,
        AD_LAST_TOUCH
    FROM all_together)

    SELECT
        lead_email,
        lead_created_date as period,
        COUNTRY_FIRST_TOUCH as country,
        CHANNEL_FIRST_TOUCH as channel,
        CAMPAIGN_FIRST_TOUCH as campaign,
        AD_FIRST_TOUCH as ad,
        0.5 as weight
    FROM unioned


{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

WITH stg_salesforce_leads AS(
    SELECT *
    FROM DEV_TRANSFORMATION.DBT_SALESFORCE.STG_SALESFORCE_LEADS
    --FROM {{ref('stg_salesforce_leads')}}
),

channels_before_submission AS (
    SELECT *
    FROM DEV_TRANSFORMATION.DBT_HEAP.CHANNELS_BEFORE_SUBMISSION
    --FROM {{ref('channels_before_submission')}}
)

SELECT
    SF_EMAIL,
    SF_NAME,
    SF_COUNTRY,
    SF_LEAD_SOURCE,
    SF_PARTNER_REF_CODE,
    SF_LEAD_CREATED_DATE,
    SF_FIRST_DEMO_DATE,
    SF_NO_SHOW_DATE,
    SF_IS_CONVERTED,
    SF_OPP_STAGE_NAME,
    OPPORTUNITY_ID,
    --WORK_EMAIL,
    --TIME_OF_SUBMISSION,
    --CHANNEL_FIRST_TOUCH,
    case
        when SF_PARTNER_REF_CODE is not null then 'partnerships'
        when CHANNEL_FIRST_TOUCH is null then 'other'
        else CHANNEL_FIRST_TOUCH
    end as CHANNEL_FIRST_TOUCH,
    --CHANNEL_LAST_TOUCH,
    case
        when SF_PARTNER_REF_CODE is not null then 'partnerships'
        when CHANNEL_LAST_TOUCH is null then 'other'
        else CHANNEL_LAST_TOUCH
    end as CHANNEL_LAST_TOUCH,
    --CAMPAIGN_FIRST_TOUCH,
    case
        when SF_PARTNER_REF_CODE is not null then null
        else CAMPAIGN_FIRST_TOUCH
    end as CAMPAIGN_FIRST_TOUCH,
    --CAMPAIGN_LAST_TOUCH,
    case
        when SF_PARTNER_REF_CODE is not null then null
        else CAMPAIGN_LAST_TOUCH
    end as CAMPAIGN_LAST_TOUCH,
    --AD_FIRST_TOUCH,
    case
        when SF_PARTNER_REF_CODE is not null then null
        else AD_FIRST_TOUCH
    end as AD_FIRST_TOUCH,
    --AD_LAST_TOUCH,
    case
        when SF_PARTNER_REF_CODE is not null then null
        else AD_LAST_TOUCH
    end as AD_LAST_TOUCH
FROM
     stg_salesforce_leads as sf
    LEFT JOIN channels_before_submission as h
        ON sf.SF_EMAIL = h.WORK_EMAIL
WHERE sf.sf_lead_source IN ('Inbound-Deel website','Inbound-Partnerships')
ORDER BY sf_lead_created_date DESC


-- KUUUUUUUUPA

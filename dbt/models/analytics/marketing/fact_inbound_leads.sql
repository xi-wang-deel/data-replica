{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with stg_salesforce_leads as(
    select
        l.lead_id,
        l.lead_email,
        l.lead_name,
        l.industry,
        l.job_title,
        l.lead_country_code,
        l.no_of_contractors,
        l.status,
        l.unqualified_reason,
        l.lead_source,
        l.partner_ref_code,
        l.lead_created_date,
        l.first_demo_date,
        l.no_show_date,
        l.is_converted,
        l.converted_date,
        l.opportunity_id,
        o.stage_name
--     FROM DEV_TRANSFORMATION.DBT_SALESFORCE.STG_SALESFORCE_LEADS l
--     left join DEV_TRANSFORMATION.DBT_SALESFORCE.stg_salesforce_opportunities o
--         on l.opportunity_id = o.opportunity_id
    from {{ref('stg_salesforce_leads')}} as l
        left join {{ref('stg_salesforce_opportunities')}} as o
            on l.opportunity_id = o.opportunity_id
),

channels_before_submission AS (
    select *
    --FROM DEV_TRANSFORMATION.DBT_HEAP.CHANNELS_BEFORE_SUBMISSION
    from {{ref('channels_before_submission')}}
)

select
    sf.lead_email,
    sf.lead_name,
    sf.industry,
    sf.job_title,
    sf.lead_country_code,
    sf.no_of_contractors,
    sf.status,
    sf.unqualified_reason,
    sf.lead_source,
    sf.partner_ref_code,
    sf.lead_created_date,
    sf.first_demo_date,
    sf.no_show_date,
    sf.is_converted,
    sf.converted_date,
    sf.opportunity_id,
    sf.stage_name,
    case
        when WORK_EMAIL is not null then 1
        else 0
    end as is_heap_joined,
    country_first_touch,
    country_last_touch,
    --TIME_OF_SUBMISSION,
    --CHANNEL_FIRST_TOUCH,
    case
        when sf.partner_ref_code is not null then 'partnerships'
        when CHANNEL_FIRST_TOUCH is null then 'other'
        else CHANNEL_FIRST_TOUCH
    end as CHANNEL_FIRST_TOUCH,
    --CHANNEL_LAST_TOUCH,
    case
        when sf.partner_ref_code is not null then 'partnerships'
        when CHANNEL_LAST_TOUCH is null then 'other'
        else CHANNEL_LAST_TOUCH
    end as CHANNEL_LAST_TOUCH,
    --CAMPAIGN_FIRST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        else CAMPAIGN_FIRST_TOUCH
    end as CAMPAIGN_FIRST_TOUCH,
    --CAMPAIGN_LAST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        else CAMPAIGN_LAST_TOUCH
    end as CAMPAIGN_LAST_TOUCH,
    --AD_FIRST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        else AD_FIRST_TOUCH
    end as AD_FIRST_TOUCH,
    --AD_LAST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        else AD_LAST_TOUCH
    end as AD_LAST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        else keyword_first_touch
    end as keyword_first_touch,
    case
        when sf.partner_ref_code is not null then null
        else keyword_last_touch
    end as keyword_last_touch,
    1 as demo_form_submitted,
    case
        when sf.first_demo_date IS NOT NULL then 1
        else 0
    end as demo_booked,
    case
        when sf.first_demo_date IS NOT NULL
            AND sf.no_show_date IS NULL
            AND sf.first_demo_date::timestamp <= current_timestamp
        then 1
        else 0
    end as demo_completed,
    iff(sf.is_converted = true, 1, 0) as demo_converted,
    iff(sf.stage_name = 'Closed Won', 1, 0) as demo_closed
from
     stg_salesforce_leads as sf
    left join channels_before_submission as h
        on sf.lead_email = h.WORK_EMAIL
where sf.lead_source in ('Inbound-Deel website','Inbound-Partnerships')
order by lead_created_date desc

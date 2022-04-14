{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with active_salesforce_leads as (
    select
        l.lead_id,
        l.lead_email,
        l.lead_name,
        l.industry,
        l.job_title,
        l.lead_country_code,
        l.no_of_contractors,
        l.company_name,
        l.company_website,
        l.lead_phone_number,
        try_cast(regexp_replace(l.lead_phone_number, '[^[:digit:]]', '') as int) as lead_phone_number_int,
        l.status,
        l.unqualified_reason,
        l.lead_source,
        l.lead_source_details,
        l.lead_owner,
        l.partner_ref_code,
        l.lead_created_date,
        l.first_demo_date,
        l.no_show_date,
        l.is_converted,
        l.converted_date,
        l.opportunity_id,
        o.stage_name
--     FROM DEV_TRANSFORMATION.DBT_SALESFORCE.active_salesforce_leads l
--     left join DEV_TRANSFORMATION.DBT_SALESFORCE.active_salesforce_opportunities o
--         on l.opportunity_id = o.opportunity_id
    from {{ ref('active_salesforce_leads') }} as l
        left join {{ ref('active_salesforce_opportunities') }} as o
            on l.opportunity_id = o.opportunity_id
),

channels_before_submission as (
    select *
    --FROM DEV_TRANSFORMATION.DBT_HEAP.CHANNELS_BEFORE_SUBMISSION
    from {{ ref('channels_before_submission') }}
)

select
    sf.lead_id,
    sf.lead_email,
    sf.lead_name,
    split_part(sf.lead_name, ' ', 1) as first_name,
    split_part(sf.lead_name, ' ', -1) as last_name,
    sf.industry,
    sf.job_title,
    sf.lead_country_code,
    sf.no_of_contractors,
    sf.company_name,
    sf.company_website,
    sf.lead_phone_number,
    sf.lead_phone_number_int,
    sf.status,
    sf.unqualified_reason,
    sf.lead_source,
    sf.lead_source_details,
    sf.lead_owner,
    sf.partner_ref_code,
    sf.lead_created_date,
    sf.first_demo_date,
    sf.no_show_date,
    sf.is_converted,
    sf.converted_date,
    sf.opportunity_id,
    sf.stage_name,
    iff(h.work_email is not null, 1, 0) as is_heap_joined,
    h.country_first_touch,
    h.country_last_touch,
    --TIME_OF_SUBMISSION,
    --CHANNEL_FIRST_TOUCH,
    case
        when sf.partner_ref_code is not null then 'partnerships'
        when sf.lead_source = 'Inbound-Self Signup' then 'self_signup'
        when sf.lead_source = 'Inbound-Intercom' then 'intercom'
        when sf.lead_source = 'Inbound-Webinar' then 'webinar'
        when sf.lead_source = 'Inbound-Event' then 'event'
        when h.channel_first_touch is null then 'other'
        else h.channel_first_touch
    end as channel_first_touch,
    --CHANNEL_LAST_TOUCH,
    case
        when sf.partner_ref_code is not null then 'partnerships'
        when sf.lead_source = 'Inbound-Self Signup' then 'self_signup'
        when sf.lead_source = 'Inbound-Intercom' then 'intercom'
        when sf.lead_source in ('Inbound-Webinar', 'Inbound - Webinar') then 'webinar'
        when sf.lead_source in ('Inbound-Event', 'Inbound - Event') then 'event'
        when h.channel_last_touch is null then 'other'
        else h.channel_last_touch
    end as channel_last_touch,
    --CAMPAIGN_FIRST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.campaign_first_touch
    end as campaign_first_touch,
    --CAMPAIGN_LAST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.campaign_last_touch
    end as campaign_last_touch,
    --AD_FIRST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.ad_first_touch
    end as ad_first_touch,
    --AD_LAST_TOUCH,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.ad_last_touch
    end as ad_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.keyword_first_touch
    end as keyword_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.keyword_last_touch
    end as keyword_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.place_first_touch
    end as place_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event') then null
        else h.place_last_touch
    end as place_last_touch,
    1 as demo_form_submitted,
    iff(sf.is_converted = true or sf.first_demo_date is not null, 1, 0) as demo_booked,
    iff(sf.is_converted = true or (sf.first_demo_date is not null
            and sf.no_show_date is null
            and sf.first_demo_date::timestamp <= current_timestamp), 1, 0) as demo_completed,
    iff(sf.is_converted = true, 1, 0) as demo_converted,
    iff(sf.stage_name = 'Closed Won', 1, 0) as demo_closed
from
     active_salesforce_leads as sf
    left join channels_before_submission as h
        on sf.lead_email = h.work_email
where sf.lead_source in ('Inbound-Deel website', 'Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event')
order by sf.lead_created_date desc
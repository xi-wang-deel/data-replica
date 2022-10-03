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
        l.country_name,
        l.account_region,
        l.no_of_contractors,
        l.company_name,
        l.company_website,
        l.company_size,
        l.lead_phone_number,
        try_cast(regexp_replace(l.lead_phone_number, '[^[:digit:]]', '') as int) as lead_phone_number_int,
        l.status,
        l.unqualified_reason,
        l.lead_source,
        l.lead_source_details,
        l.lead_owner,
        l.partner_ref_code,
        l.inbound_product_interest,
        l.sfdc_campaign,
        l.lead_created_date,
        l.first_demo_date,
        l.no_show_date,
        l.is_converted,
        l.converted_date,
        l.opportunity_id,
        o.stage_name
    from --transformation.dbt_salesforce.active_salesforce_leads as l
        {{ ref('active_salesforce_leads') }} as l
        left join --transformation.dbt_salesforce.active_salesforce_opportunities as o
            {{ ref('active_salesforce_opportunities') }} as o
            on l.opportunity_id = o.opportunity_id
),

channels_before_submission as (
    select *
    from --transformation.dbt_heap.channels_before_submission
        {{ ref('channels_before_submission') }}
),

linkedin_lgf_hubspot_campaign as (
    select
        property_email,
        split_part(split_part(property_hs_analytics_last_url, 'utm_campaign=', 2), '&', 1) as campaign
    from --raw.hubspot.contact
        {{ source('hubspot','contact') }}
    where id in (select distinct hubspot_id_c
                 from --raw.salesforce.lead
                    {{ source('salesforce','lead') }}
                 where lead_source = 'Inbound-LinkedIn' and lead_source_detail_c = 'Standard')
),

sfdc_download_campaigns as (
    select
        cm.lead_id,
        c.name as campaign_name
    from --raw.salesforce.campaign_member cm
        {{ source('salesforce','campaign_member') }} cm
    left join --raw.salesforce.campaign c
        {{ source('salesforce','campaign') }} c
        on cm.campaign_id = c.id
    where cm.lead_id is not null
        and ((c.name ilike '%paid%' and not c.name ilike '%book a demo%') or c.name ilike '%linkedin ad%')
    qualify row_number() over (partition by cm.lead_id order by cm.created_date desc) = 1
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
    sf.country_name,
    sf.account_region,
    sf.no_of_contractors,
    sf.company_name,
    sf.company_website,
    sf.company_size,
    sf.lead_phone_number,
    sf.lead_phone_number_int,
    sf.status,
    sf.unqualified_reason,
    sf.lead_source,
    sf.lead_source_details,
    sf.lead_owner,
    sf.partner_ref_code,
    sf.inbound_product_interest,
    sf.sfdc_campaign,
    sf.lead_created_date,
    sf.first_demo_date,
    sf.no_show_date,
    sf.is_converted,
    sf.converted_date,
    sf.opportunity_id,
    sf.stage_name,
    iff(h.work_email is not null, 1, 0) as is_heap_joined,
    h.device_first_touch,
    h.device_last_touch,
    h.country_first_touch,
    h.country_last_touch,
    case
        when sf.partner_ref_code is not null or sf.lead_source = 'Inbound-Partnerships' then 'partnerships'
        when sf.lead_source = 'Inbound-Self Signup' then 'self_signup'
        when sf.lead_source = 'Inbound-Intercom' then 'intercom'
        when sf.lead_source in ('Inbound-Webinar', 'Inbound - Webinar') then 'webinar'
        when sf.lead_source in ('Inbound-Event', 'Inbound - Event') then 'event'
        when sf.lead_source = 'Inbound-In-App' then 'in-app'
        when sf.lead_source = 'Inbound-G2' then 'g2'
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'linkedin_paid_ads'
        when sf.lead_source = 'Inbound-Deel website' and sf.lead_source_details = 'Gated Content' and sdc.lead_id is not null then 'other_paid_ads'
        when h.channel_first_touch is null then 'other'
        else h.channel_first_touch
    end as channel_first_touch,
    case
        when sf.partner_ref_code is not null or sf.lead_source = 'Inbound-Partnerships' then 'partnerships'
        when sf.lead_source = 'Inbound-Self Signup' then 'self_signup'
        when sf.lead_source = 'Inbound-Intercom' then 'intercom'
        when sf.lead_source in ('Inbound-Webinar', 'Inbound - Webinar') then 'webinar'
        when sf.lead_source in ('Inbound-Event', 'Inbound - Event') then 'event'
        when sf.lead_source = 'Inbound-In-App' then 'in-app'
        when sf.lead_source = 'Inbound-G2' then 'g2'
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'linkedin_paid_ads'
        when sf.lead_source = 'Inbound-Deel website' and sf.lead_source_details = 'Gated Content' and sdc.lead_id is not null then 'other_paid_ads'
        when h.channel_last_touch is null then 'other'
        else h.channel_last_touch
    end as channel_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then lgf.campaign
        when sf.lead_source = 'Inbound-Deel website' and sf.lead_source_details = 'Gated Content' and sdc.lead_id is not null then sdc.campaign_name
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
        else h.campaign_first_touch
    end as campaign_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then lgf.campaign
        when sf.lead_source = 'Inbound-Deel website' and sf.lead_source_details = 'Gated Content' and sdc.lead_id is not null then sdc.campaign_name
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
        else h.campaign_last_touch
    end as campaign_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'lead_gen_form'
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.ad_first_touch = ('') or h.ad_first_touch is null) then null --some google ads registered as null and blank
        else h.ad_first_touch
    end as ad_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'lead_gen_form'
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.ad_last_touch = ('') or h.ad_last_touch is null) then null --some google ads registered as null and blank
        else h.ad_last_touch
    end as ad_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.keyword_first_touch = ('') or h.keyword_first_touch is null) then null --some google kws registered as null and blank
        else h.keyword_first_touch
    end as keyword_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.keyword_last_touch = ('') or h.keyword_last_touch is null) then null --some google kws registered as null and blank
        else h.keyword_last_touch
    end as keyword_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
        else h.place_first_touch
    end as place_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source in ('Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom', 'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn', 'Inbound-In-App', 'Inbound-G2') then null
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
    left join linkedin_lgf_hubspot_campaign lgf
        on lgf.property_email = sf.lead_email
    left join sfdc_download_campaigns sdc
        on sdc.lead_id = sf.lead_id
where sf.lead_source in ('Inbound-Deel website', 'Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom',
                         'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn',
                         'Inbound-In-App', 'Inbound-G2', 'Inbound-Lead Buy')
order by sf.lead_created_date desc
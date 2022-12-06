{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with active_salesforce_leads as (
    select
        l.lead_id as id,
        'lead' as lead_or_contact,
        l.lead_email as email,
        l.lead_name as name,
        l.industry,
        l.job_title,
        l.lead_country_code as country_code,
        l.country_name,
        l.account_region,
        l.company_name,
        l.company_website,
        l.no_of_contractors as company_size,
        l.lead_phone_number as phone_number,
        l.status,
        l.unqualified_reason,
        l.lead_source,
        l.lead_source_details,
        l.lead_owner as owner_id,
        l.partner_ref_code,
        l.inbound_product_interest,
        l.sfdc_campaign,
        l.hubspot_id,
        l.lead_created_date as created_date,
        l.first_demo_date,
        l.of_scheduled_demos,
        l.of_completed_demos,
        l.no_show_date,
        l.is_converted,
        l.converted_date,
        l.opportunity_id,
        l.opp_stage_name,
        l.opp_account_id,
        l.opp_created_date
    from --transformation.dbt_salesforce.active_salesforce_leads as l
        {{ ref('active_salesforce_leads') }} as l
),

active_salesforce_contacts as (
    select
        c.contact_id as id,
        'contact' as lead_or_contact,
        c.contact_email as email,
        c.contact_name as name,
        null as industry,
        c.title as job_title,
        c.country_code,
        c.country_name,
        c.account_region,
        null as company_name,
        null as company_website,
        c.company_size,
        c.phone_number,
        null as status,
        null as unqualified_reason,
        c.lead_source,
        c.lead_source_details,
        c.owner_id,
        c.partner_ref_code,
        c.inbound_product_interest,
        c.sfdc_campaign,
        c.hubspot_id,
        c.created_date,
        c.first_demo_date,
        c.of_scheduled_demos,
        c.of_completed_demos,
        null as no_show_date,
        0 as is_converted,
        null as converted_date,
        opportunity_id,
        opp_stage_name,
        opp_account_id,
        opp_created_date
    from --raw.salesforce.contact c
        {{ ref('active_salesforce_contacts') }} as c
    where c.contact_email is not null
        and (c.first_demo_date is not null or c.contact_source is not null)
),

active_salesforce_lead_contact as (
    select *
    from active_salesforce_leads
    union
    select *
    from active_salesforce_contacts
),

unified_salesforce_lead_contact as (
    select *
    from active_salesforce_lead_contact a
    qualify row_number() over (partition by a.email order by a.created_date) = 1
),

channels_before_submission as (
    select *
    from --transformation.dbt_heap.channels_before_submission
        {{ ref('channels_before_submission') }}
)

select
    sf.id,
    sf.lead_or_contact,
    sf.email,
    sf.name,
    split_part(sf.name, ' ', 1) as first_name,
    split_part(sf.name, ' ', -1) as last_name,
    sf.industry,
    sf.job_title,
    sf.country_code,
    sf.company_name,
    sf.company_website,
    sf.company_size,
    sf.phone_number,
    sf.status,
    sf.unqualified_reason,
    sf.lead_source,
    sf.lead_source_details,
    sf.owner_id,
    sf.partner_ref_code,
    sf.hubspot_id,
    sf.created_date,
    sf.first_demo_date,
    sf.of_scheduled_demos,
    sf.of_completed_demos,
    sf.no_show_date,
    sf.is_converted,
    sf.converted_date,
    sf.opportunity_id,
    sf.opp_stage_name,
    sf.opp_created_date,
    iff(h.work_email is not null, 1, 0) as is_heap_joined,
    h.device_first_touch,
    h.device_last_touch,
    coalesce(h.country_first_touch, sf.country_name) as country_first_touch,
    coalesce(h.country_last_touch, sf.country_name) as country_last_touch,
    case
        when sf.partner_ref_code is not null then 'other'
        when h.channel_first_touch is null then 'other'
        else h.channel_group_first_touch
    end as channel_group_first_touch,
    case
        when sf.partner_ref_code is not null then 'partnerships'
        when h.channel_last_touch is null then 'other'
        else h.channel_group_last_touch
    end as channel_group_last_touch,
    case
        when sf.partner_ref_code is not null then 'partnerships'
        when h.channel_first_touch is null then 'other'
        else h.channel_first_touch
    end as channel_first_touch,
    case
        when sf.partner_ref_code is not null then 'partnerships'
        when h.channel_last_touch is null then 'other'
        else h.channel_last_touch
    end as channel_last_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.campaign_first_touch
    end as campaign_first_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.campaign_last_touch
    end as campaign_last_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.ad_first_touch
    end as ad_first_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.ad_last_touch
    end as ad_last_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.keyword_first_touch
    end as keyword_first_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.keyword_last_touch
    end as keyword_last_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.place_first_touch
    end as place_first_touch,
    case
        when sf.partner_ref_code is not null then null
        else h.place_last_touch
    end as place_last_touch,
    1 as object_created,
    iff(sf.first_demo_date is not null or sf.of_scheduled_demos > 0, 1, 0) as demo_booked,
    iff((sf.first_demo_date is not null and sf.no_show_date is null and sf.first_demo_date::timestamp <= current_timestamp) or sf.of_completed_demos > 0, 1, 0) as demo_completed,
    iff(sf.is_converted = true, 1, 0) as converted_to_contact,
    iff(sf.opportunity_id is not null, 1, 0) as converted_to_opp,
    iff(sf.opp_stage_name = 'Closed Won', 1, 0) as opp_closed_won
from
     unified_salesforce_lead_contact as sf
    left join channels_before_submission as h
        on sf.email = h.work_email
where sf.lead_source in ('Outbound-AE', 'Outbound-Alliance', 'Outbound-Amplemarket', 'Outbound-Apollo', 'Outbound-Chilipiper Demo Booking', 'Outbound-SDR', 'Outbound-Outreach.io', 'Outbound-LinkedIn')
order by sf.created_date desc
{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with active_salesforce_leads as (
    select
        lead_id as id,
        'lead' as lead_or_contact,
        lead_email as email,
        lead_name as name,
        industry,
        job_title,
        lead_country_code as country_code,
        country_name,
        account_region,
        company_name,
        company_website,
        no_of_contractors as company_size,
        lead_phone_number as phone_number,
        status,
        lead_source,
        lead_source_details,
        lead_owner as owner_id,
        partner_ref_code,
        inbound_product_interest,
        sfdc_utm_campaign,
        hubspot_id,
        lead_created_date as created_date,
        first_demo_date,
        of_scheduled_demos,
        of_completed_demos,
        is_no_show,
        is_converted,
        converted_date,
        unqualified_reason_other,
        unqualified_reason,
        opportunity_id,
        opp_stage_name,
        opp_account_id,
        opp_created_date,
        sales_qualified_date,
        opp_type
    from --transformation.dbt_salesforce.active_salesforce_leads
        {{ ref('active_salesforce_leads') }}
),

active_salesforce_contacts as (
    select
        contact_id as id,
        'contact' as lead_or_contact,
        contact_email as email,
        contact_name as name,
        null as industry,
        title as job_title,
        country_code,
        country_name,
        account_region,
        null as company_name,
        null as company_website,
        company_size,
        phone_number,
        null as status,
        lead_source,
        lead_source_details,
        owner_id,
        partner_ref_code,
        inbound_product_interest,
        sfdc_utm_campaign,
        hubspot_id,
        created_date,
        first_demo_date,
        of_scheduled_demos,
        of_completed_demos,
        is_no_show,
        0 as is_converted,
        null as converted_date,
        null as unqualified_reason_other,
        null as unqualified_reason,
        opportunity_id,
        opp_stage_name,
        opp_account_id,
        opp_created_date,
        sales_qualified_date,
        opp_type
    from --raw.salesforce.contact
        {{ ref('active_salesforce_contacts') }}
    where
        contact_email is not null
        and (first_demo_date is not null or contact_source is not null)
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
    from active_salesforce_lead_contact
    qualify row_number() over (partition by email order by created_date) = 1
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
    sf.lead_source,
    sf.lead_source_details,
    sf.owner_id,
    sf.partner_ref_code,
    sf.hubspot_id,
    sf.created_date,
    sf.first_demo_date,
    sf.of_scheduled_demos,
    sf.of_completed_demos,
    sf.is_no_show,
    sf.is_converted,
    sf.converted_date,
    sf.unqualified_reason_other,
    sf.unqualified_reason,
    sf.opportunity_id,
    sf.opp_account_id,
    sf.opp_stage_name,
    sf.opp_created_date,
    sf.sales_qualified_date,
    sf.opp_type,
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
    iff(
        (sf.first_demo_date is not null and not sf.is_no_show and sf.first_demo_date::timestamp <= current_timestamp) or sf.of_completed_demos > 0,
        1,
        0
    ) as demo_completed,
    iff(sf.is_converted = true, 1, 0) as converted_to_contact,
    iff(
        sf.opportunity_id is not null
        and (sf.sales_qualified_date is not null or sf.opp_stage_name not in ('Pre-Qualification', 'Interest', 'Closed Lost')),
        1,
        0
    ) as converted_to_opp,
    iff(sf.opp_stage_name = 'Closed Won', 1, 0) as opp_closed_won
from
    unified_salesforce_lead_contact as sf
    left join channels_before_submission as h
        on sf.email = h.work_email
where
    sf.lead_source in (
        'Outbound-AE',
        'Outbound-Alliance',
        'Outbound-Amplemarket',
        'Outbound-Apollo',
        'Outbound-Chilipiper Demo Booking',
        'Outbound-SDR',
        'Outbound-Outreach.io',
        'Outbound-LinkedIn'
    )
order by sf.created_date desc

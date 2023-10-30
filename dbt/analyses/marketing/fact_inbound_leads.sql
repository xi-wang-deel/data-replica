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
        lead_created_date,
        null as contact_created_date,
        -- created_date will be the min created timestamp for out of both lead+contact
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
        opp_type,
        has_hr_demo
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
        lead_created_date,
        created_date as contact_created_date,
        least(
            coalesce(lead_created_date::timestamp, current_timestamp),
            coalesce(created_date::timestamp, current_timestamp)
        ) as created_date,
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
        opp_type,
        has_hr_demo
    from --transformation.dbt_salesforce.active_salesforce_contacts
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
    -- If a contact exists, use row with the minimum contact created_at, if not use the lead's minimum created_at
    qualify row_number() over (partition by email order by lead_or_contact, created_date) = 1
),

channels_before_submission as (
    select *
    from --transformation.dbt_heap.channels_before_submission
        {{ ref('channels_before_submission') }}
),

sf_utm_campaign_attribution as (
    select *
    from --transformation.dbt_salesforce.sf_utm_campaign_attribution
        {{ ref('sf_utm_campaign_attribution') }}
),

linkedin_lgf_hubspot_campaign as (
    select
        property_email,
        split_part(split_part(property_hs_analytics_last_url, 'utm_campaign=', 2), '&', 1) as campaign
    from --raw.hubspot.contact
        {{ source('hubspot','contact') }}
    where id in (
        select distinct hubspot_id_c
        from --raw.salesforce.lead
            {{ source('salesforce','lead') }}
        where lead_source = 'Inbound-LinkedIn' and lead_source_detail_c = 'Standard'
    )
),

sfdc_download_campaigns as (
    select
        cm.lead_id,
        c.name as campaign_name
    from --raw.salesforce.campaign_member cm
        {{ source('salesforce','campaign_member') }} as cm
        left join --raw.salesforce.campaign c
            {{ source('salesforce','campaign') }} as c
            on cm.campaign_id = c.id
    where
        cm.lead_id is not null
        and (c.name ilike '%paid%' or c.name ilike '%linkedin ad%' or c.name ilike '%facebook ad%' or c.name ilike '%email-newsletter%')
    qualify row_number() over (partition by cm.lead_id order by cm.created_date desc) = 1
),

first_lead_contact_by_account as (
    select
        opp_account_id,
        id as lead_contact_id
    from unified_salesforce_lead_contact
    qualify row_number() over (partition by opp_account_id order by created_date desc) = 1
),

revenue_by_account as (
    select
        lc.lead_contact_id,
        sum(r.revenue_in_usd) as revenue
    from analytics.dbt_revenue.fact_revenues as r
        inner join analytics.dbt_postgres_rds.dim_organization as org
            on r.organization_id = org.organization_id
        left join first_lead_contact_by_account as lc
            on org.account_id = lc.opp_account_id
    group by 1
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
    sf.country_name,
    sf.account_region,
    sf.company_name,
    sf.company_website,
    case
        when replace(sf.company_size, ' ', '') in ('0-1', '1-1', '1-10', '1to10', '2-10', '1-50', '10-15', '1-15', 'SMB') then '1. Lower SMB: 1-50'
        when replace(sf.company_size, ' ', '') in ('11-50', '11to50', '21-50') then '1. Lower SMB: 1-50'
        when
            replace(sf.company_size, ' ', '') in ('51-200', '51to200', '50-100', '51-200employess', '50-200', '100-200', '101-250', '51-100')
            then '2. Upper SMB: 51-200'
        when
            replace(sf.company_size, ' ', '') in ('201-500', '201to500', '200-500', '251-500', '200-500', 'Medium(200-499Employees)', 'MM')
            then '3. Lower MM: 201-500'
        when
            replace(sf.company_size, ' ', '') in ('501-1000', '500-1000', '501-1,000', '501to1000', '201-1000', '200-1000', '>850')
            then '4. Upper MM: 501-2000'
        when
            replace(sf.company_size, ' ', '') in ('1001-5000', '1,001-5,000employees', '1,001-5,000', '1001to5000', '201-2000', '200-2000')
            then '4. Upper MM: 501-2000'
        when replace(
            sf.company_size, ' ', '') in (
            '5001-10000', '5001-1000', '5,001-10,000', '5001to10000', '5001-10,000', '10,001+', '1K+', '10000+', '31K+', '10001+', '10001to100000000',
            '16K+', '7.5K+', 'Enterprise', '2,000-5,000', '8.5K+', '58K+', '44K+', '34K+'
        ) then '5. Ent: 2000+'
        when try_cast(replace(replace(sf.company_size, '+', ''), ',', '') as int) between 0 and 50 then '1. Lower SMB: 1-50'
        when try_cast(replace(replace(sf.company_size, '+', ''), ',', '') as int) between 51 and 200 then '2. Upper SMB: 51-200'
        when try_cast(replace(replace(sf.company_size, '+', ''), ',', '') as int) between 201 and 500 then '3. Lower MM: 201-500'
        when try_cast(replace(replace(sf.company_size, '+', ''), ',', '') as int) between 501 and 2000 then '4. Upper MM: 501-2000'
        when try_cast(replace(replace(sf.company_size, '+', ''), ',', '') as int) > 2000 then '5. Ent: 2000+'
        else 'N/A'
    end as company_size,
    sf.phone_number,
    sf.status,
    sf.lead_source,
    sf.lead_source_details,
    sf.owner_id,
    sf.partner_ref_code,
    sf.inbound_product_interest,
    sf.sfdc_utm_campaign,
    sf.hubspot_id,
    sf.lead_created_date,
    sf.contact_created_date,
    sf.created_date,
    sf.first_demo_date,
    sf.of_scheduled_demos,
    sf.of_completed_demos,
    sf.is_converted,
    sf.converted_date,
    sf.unqualified_reason_other,
    sf.unqualified_reason,
    sf.opportunity_id,
    sf.opp_stage_name,
    sf.opp_account_id,
    sf.opp_created_date,
    sf.sales_qualified_date,
    sf.opp_type,
    sf.has_hr_demo,
    sf.is_no_show,
    iff(h.work_email is not null, 1, 0) as is_heap_joined,
    h.device_first_touch,
    h.device_last_touch,
    coalesce(h.country_first_touch, sf.country_name) as country_first_touch,
    coalesce(h.country_last_touch, sf.country_name) as country_last_touch,
    case
        when h.channel_group_first_touch is null and sf.lead_source = 'Inbound-Lead Buy' then 'paid-content-syndication'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%linkedin ad%' then 'linkedin'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%facebook ad%' then 'facebook'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%email%' then 'email-newsletter'
        when sf.partner_ref_code is not null or sf.lead_source = 'Inbound-Partnerships' then 'nonpaid'
        when
            sf.lead_source in (
                'Inbound-Webinar',
                'Inbound - Webinar',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Event',
                'Inbound - Event',
                'Inbound-In-App',
                'Inbound-Tradeshow'
            )
            then 'nonpaid'
        when sf.lead_source = 'Inbound-G2' then 'review-sites'
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'linkedin'
        when sf.lead_source = 'Inbound-Facebook' and sf.lead_source_details = 'Standard' then 'facebook'
        when h.channel_group_first_touch is null and suc.channel_group is not null then suc.channel_group
        when h.channel_group_first_touch is null then 'other'
        else h.channel_group_first_touch
    end as channel_group_first_touch,
    case
        when h.channel_group_last_touch is null and sf.lead_source = 'Inbound-Lead Buy' then 'paid-content-syndication'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%linkedin ad%' then 'linkedin'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%facebook ad%' then 'facebook'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%email%' then 'email-newsletter'
        when sf.partner_ref_code is not null or sf.lead_source = 'Inbound-Partnerships' then 'nonpaid'
        when
            sf.lead_source in (
                'Inbound-Webinar',
                'Inbound - Webinar',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Event',
                'Inbound - Event',
                'Inbound-In-App',
                'Inbound-Tradeshow'
            )
            then 'nonpaid'
        when sf.lead_source = 'Inbound-G2' then 'review-sites'
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'linkedin'
        when sf.lead_source = 'Inbound-Facebook' and sf.lead_source_details = 'Standard' then 'facebook'
        when h.channel_group_last_touch is null and suc.channel_group is not null then suc.channel_group
        when h.channel_group_last_touch is null then 'other'
        else h.channel_group_last_touch
    end as channel_group_last_touch,
    case
        when h.channel_first_touch is null and sf.lead_source = 'Inbound-Lead Buy' then 'paid-content-syndication'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%linkedin ad%' then 'linkedin_paid_ads'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%facebook ad%' then 'facebook_paid_ads'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%email%' then 'email-newsletter'
        when sf.partner_ref_code is not null or sf.lead_source = 'Inbound-Partnerships' then 'partnerships'
        when sf.lead_source = 'Inbound-Self Signup' then 'self_signup'
        when sf.lead_source = 'Inbound-Intercom' then 'intercom'
        when sf.lead_source in ('Inbound-Webinar', 'Inbound - Webinar') then 'webinar'
        when sf.lead_source in ('Inbound-Event', 'Inbound - Event') then 'event'
        when sf.lead_source = 'Inbound-Tradeshow' then 'tradeshow'
        when sf.lead_source = 'Inbound-In-App' then 'in-app'
        when sf.lead_source = 'Inbound-G2' then 'g2'
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'linkedin_paid_ads'
        when sf.lead_source = 'Inbound-Facebook' and sf.lead_source_details = 'Standard' then 'facebook_paid_ads'
        when h.channel_first_touch is null and suc.channel is not null then suc.channel
        when h.channel_first_touch is null then 'other'
        else h.channel_first_touch
    end as channel_first_touch,
    case
        when h.channel_last_touch is null and sf.lead_source = 'Inbound-Lead Buy' then 'paid-content-syndication'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%linkedin ad%' then 'linkedin_paid_ads'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%facebook ad%' then 'facebook_paid_ads'
        when sdc.lead_id is not null and sdc.campaign_name ilike '%email%' then 'email-newsletter'
        when sf.partner_ref_code is not null or sf.lead_source = 'Inbound-Partnerships' then 'partnerships'
        when sf.lead_source = 'Inbound-Self Signup' then 'self_signup'
        when sf.lead_source = 'Inbound-Intercom' then 'intercom'
        when sf.lead_source in ('Inbound-Webinar', 'Inbound - Webinar') then 'webinar'
        when sf.lead_source in ('Inbound-Event', 'Inbound - Event') then 'event'
        when sf.lead_source = 'Inbound-Tradeshow' then 'tradeshow'
        when sf.lead_source = 'Inbound-In-App' then 'in-app'
        when sf.lead_source = 'Inbound-G2' then 'g2'
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'linkedin_paid_ads'
        when sf.lead_source = 'Inbound-Facebook' and sf.lead_source_details = 'Standard' then 'facebook_paid_ads'
        when h.channel_last_touch is null and suc.channel is not null then suc.channel
        when h.channel_last_touch is null then 'other'
        else h.channel_last_touch
    end as channel_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then lgf.campaign
        when sdc.lead_id is not null then sdc.campaign_name
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        when
            h.channel_first_touch is null and h.campaign_first_touch is null and suc.channel is not null and suc.sfdc_utm_campaign is not null
            then suc.sfdc_utm_campaign
        else h.campaign_first_touch
    end as campaign_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then lgf.campaign
        when sdc.lead_id is not null then sdc.campaign_name
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        when
            h.channel_last_touch is null and h.campaign_last_touch is null and suc.channel is not null and suc.sfdc_utm_campaign is not null
            then suc.sfdc_utm_campaign
        else h.campaign_last_touch
    end as campaign_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'lead_gen_form'
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.ad_first_touch = ('') or h.ad_first_touch is null) then null --some google ads registered as null and blank
        when
            h.channel_first_touch is null and h.ad_first_touch is null and suc.channel is not null and suc.sfdc_utm_content is not null
            then suc.sfdc_utm_content
        else h.ad_first_touch
    end as ad_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when sf.lead_source = 'Inbound-LinkedIn' and sf.lead_source_details = 'Standard' then 'lead_gen_form'
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.ad_last_touch = ('') or h.ad_last_touch is null) then null --some google ads registered as null and blank
        when
            h.channel_last_touch is null and h.ad_last_touch is null and suc.channel is not null and suc.sfdc_utm_content is not null
            then suc.sfdc_utm_content
        else h.ad_last_touch
    end as ad_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.keyword_first_touch = ('') or h.keyword_first_touch is null) then null --some google kws registered as null and blank
        else h.keyword_first_touch
    end as keyword_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        when h.channel_first_touch = 'google_paid_ads' and h.channel_last_touch = 'google_paid_ads' and h.campaign_first_touch = h.campaign_last_touch and (h.keyword_last_touch = ('') or h.keyword_last_touch is null) then null --some google kws registered as null and blank
        else h.keyword_last_touch
    end as keyword_last_touch,
    case
        when sf.partner_ref_code is not null then null
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        else h.place_first_touch
    end as place_first_touch,
    case
        when sf.partner_ref_code is not null then null
        when
            sf.lead_source in (
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Inbound-Intercom',
                'Inbound-Webinar',
                'Inbound-Event',
                'Inbound - Webinar',
                'Inbound - Event',
                'Inbound-LinkedIn',
                'Inbound-In-App',
                'Inbound-G2'
            )
            then null
        else h.place_last_touch
    end as place_last_touch,
    1 as object_created,
    iff(sf.first_demo_date is not null or sf.of_scheduled_demos > 0, 1, 0) as demo_booked,
    iff(
        (sf.first_demo_date is not null and not sf.is_no_show is null and sf.first_demo_date::timestamp <= current_timestamp)
        or sf.of_completed_demos > 0,
        1,
        0
    ) as demo_completed,
    iff(sf.is_converted = true, 1, 0) as converted_to_contact,
    iff(sf.opportunity_id is not null and sf.sales_qualified_date is not null, 1, 0) as converted_to_opp,
    iff(sf.opp_stage_name = 'Closed Won', 1, 0) as opp_closed_won,
    ra.revenue
from
    unified_salesforce_lead_contact as sf
    left join channels_before_submission as h
        on sf.email = h.work_email
    left join linkedin_lgf_hubspot_campaign as lgf
        on sf.email = lgf.property_email
    left join sfdc_download_campaigns as sdc
        on sf.id = sdc.lead_id
    left join revenue_by_account as ra
        on sf.id = ra.lead_contact_id
    left join sf_utm_campaign_attribution as suc
        on sf.email = suc.email
where
    sf.lead_source in (
        'Inbound-Deel website', 'Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom',
        'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn',
        'Inbound-In-App', 'Inbound-G2', 'Inbound-Lead Buy', 'Inbound-Tradeshow', 'Inbound-Roots-Website',
        'Inbound-Maimai', 'Inbound-Itjuzi', 'Inbound-Facebook'
    )

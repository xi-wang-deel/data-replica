{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with fact_inbound_leads as (
    select
        lead_id,
        lead_email,
        lead_name,
        first_name,
        last_name,
        industry,
        job_title,
        lead_country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        lead_phone_number,
        lead_phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        lead_owner,
        partner_ref_code,
        inbound_product_interest,
        lead_created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        stage_name,
        opportunity_id,
        is_heap_joined,
        device_first_touch,
        device_last_touch,
        country_first_touch,
        country_last_touch,
        channel_first_touch,
        channel_last_touch,
        campaign_first_touch,
        campaign_last_touch,
        ad_first_touch,
        ad_last_touch,
        keyword_first_touch,
        keyword_last_touch,
        place_first_touch,
        place_last_touch,
        case when
                coalesce(device_first_touch,'empty') = coalesce(device_last_touch,'empty')
                and coalesce(country_first_touch,'empty') = coalesce(country_last_touch,'empty')
                and coalesce(channel_first_touch,'empty') = coalesce(channel_last_touch,'empty')
                and coalesce(campaign_first_touch,'empty') = coalesce(campaign_last_touch,'empty')
                and coalesce(ad_first_touch,'empty') = coalesce(ad_last_touch,'empty')
                and coalesce(keyword_first_touch,'empty') = coalesce(keyword_last_touch,'empty')
                and coalesce(place_first_touch,'empty') = coalesce(place_last_touch,'empty')
            then 0
            else 1
        end as to_split,
        demo_form_submitted,
        demo_booked,
        demo_completed,
        demo_converted,
        demo_closed
    --from DEV_ANALYTICS.DBT_MARKETING.FACT_INBOUND_LEADS fil
    from {{ ref('fact_inbound_leads') }}
),

combined as (
    select
        lead_id,
        lead_email,
        lead_name,
        first_name,
        last_name,
        industry,
        job_title,
        lead_country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        lead_phone_number,
        lead_phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        lead_owner,
        partner_ref_code,
        inbound_product_interest,
        lead_created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        stage_name,
        opportunity_id,
        is_heap_joined,
        device_first_touch as device,
        country_first_touch as country,
        channel_first_touch as channel,
        campaign_first_touch as campaign,
        ad_first_touch as ad,
        keyword_first_touch as keyword,
        place_first_touch as place,
        demo_form_submitted as demo_form_submitted,
        demo_booked,
        demo_completed,
        demo_converted,
        demo_closed
    from fact_inbound_leads
    where to_split = 0
    union all
    select
        lead_id,
        lead_email,
        lead_name,
        first_name,
        last_name,
        industry,
        job_title,
        lead_country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        lead_phone_number,
        lead_phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        lead_owner,
        partner_ref_code,
        inbound_product_interest,
        lead_created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        stage_name,
        opportunity_id,
        is_heap_joined,
        device_first_touch as device,
        country_first_touch as country,
        channel_first_touch as channel,
        campaign_first_touch as campaign,
        ad_first_touch as ad,
        keyword_first_touch as keyword,
        place_first_touch as place,
        demo_form_submitted * 0.5 as demo_form_submitted,
        demo_booked * 0.5 as demo_booked,
        demo_completed * 0.5 as demo_completed,
        demo_converted * 0.5 as demo_converted,
        demo_closed * 0.5 as demo_closed
    from fact_inbound_leads
    where to_split = 1
    union all
    select
        lead_id,
        lead_email,
        lead_name,
        first_name,
        last_name,
        industry,
        job_title,
        lead_country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        lead_phone_number,
        lead_phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        lead_owner,
        partner_ref_code,
        inbound_product_interest,
        lead_created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        stage_name,
        opportunity_id,
        is_heap_joined,
        device_last_touch as device,
        country_last_touch as country,
        channel_last_touch as channel,
        campaign_last_touch as campaign,
        ad_last_touch as ad,
        keyword_last_touch as keyword,
        place_last_touch as place,
        demo_form_submitted * 0.5 as demo_form_submitted,
        demo_booked * 0.5 as demo_booked,
        demo_completed * 0.5 as demo_completed,
        demo_converted * 0.5 as demo_converted,
        demo_closed * 0.5 as demo_closed
    from fact_inbound_leads
    where to_split = 1
),

google_ids as (
    select
        campaign_id::varchar as campaign_id, 
        max(campaign_name) as campaign_name
    from {{ ref('stg_google_campaign_day_aggr') }}
    group by 1
),

opp_accounts as (
    select distinct
        opportunity_id,
        account_id
    from --analytics.dbt_sales.salesforce_model
        {{ ref('salesforce_model') }}
    where opportunity_id is not null
),

base as (
select
    com.lead_id,
    com.lead_email,
    com.lead_name,
    com.first_name,
    com.last_name,
    com.industry,
    com.job_title,
    com.lead_country_code,
    com.country_name,
    com.account_region,
    com.no_of_contractors,
    com.company_name,
    com.company_website,
    com.company_size,
    com.lead_phone_number,
    com.lead_phone_number_int,
    com.status,
    com.unqualified_reason,
    com.lead_source,
    com.lead_source_details,
    com.lead_owner,
    com.partner_ref_code,
    com.inbound_product_interest,
    com.lead_created_date,
    com.first_demo_date,
    com.no_show_date,
    com.is_converted,
    com.converted_date,
    com.stage_name,
    com.opportunity_id,
    coalesce(smo.account_id, sml.account_id) as account_id,
    com.is_heap_joined,
    com.device,
    com.country,
    com.channel,
    coalesce(gi.campaign_name, com.campaign) as campaign,
    case
        when coalesce(gi.campaign_name, com.campaign) = 'no_name_provided' then 'not_matched'
        when (coalesce(gi.campaign_name, com.campaign) ilike '%nam%'
                or coalesce(gi.campaign_name, com.campaign) like '%na%' 
                or coalesce(gi.campaign_name, com.campaign) like 'us%' 
                or coalesce(gi.campaign_name, com.campaign) = 'rs_prosp_fb_lal1') 
            and coalesce(gi.campaign_name, com.campaign) not ilike '%name%' 
            then 'nam'
        when (coalesce(gi.campaign_name, com.campaign) ilike '%apac%' 
                or coalesce(gi.campaign_name, com.campaign) ilike 'sg%') 
            then 'apac'
        when (coalesce(gi.campaign_name, com.campaign) ilike '%emea%' 
                or coalesce(gi.campaign_name, com.campaign) like '%eu%' 
                or coalesce(gi.campaign_name, com.campaign) like 'uk%' 
                or coalesce(gi.campaign_name, com.campaign) ilike '%baltic%') 
            then 'emea'
        when (coalesce(gi.campaign_name, com.campaign) ilike '%africa%' 
                or coalesce(gi.campaign_name, com.campaign) like '%sa%') 
            then 'africa'
        when (coalesce(gi.campaign_name, com.campaign) ilike '%latam%' 
                or coalesce(gi.campaign_name, com.campaign) ilike '%brazil%' 
                or coalesce(gi.campaign_name, com.campaign) ilike '%mexico%') 
            then 'latam'
        when coalesce(gi.campaign_name, com.campaign) ilike '%ww%' then 'worldwide'
        when coalesce(gi.campaign_name, com.campaign) ilike '%row%' then 'rest of world'
        when coalesce(gi.campaign_name, com.campaign) in (
                'rs+_fb_rtg_top5onsite',
                'fb_oohtest_lal_june2021+-+version+b',
                'fb_oohtest_lal_june2021 - version a',
                'rs _fb_rtg_top5onsite',
                'full video_awareness',
                'fb_oohtest_lal_june2021+-+version+c',
                'rfh-conference_li_2021',
                'rfh-conference_fb_2021',
                'kb - website visitors l60 - demo page  - static',
                'full+video_awareness',
                'ooh+test',
                'tier2_prospecting_conversions',
                'kb - discovery -remarketing',
                'kb_retargeting_conversations_ads',
                'rs_fb_rtg_request',
                'rs_fb_rtg_engagedpost',
                'website conversions - jan 19, 2021',
                'li_oohcreative-test_june2021',
                'fb_oohtest_lal_june2021 - version b',
                'fb_oohtest_lal_june2021 - version d',
                'fb_oohtest_lal_june2021+-+version+d',
                'website conversions - jan 19th - non list',
                'kb+-+website+visitors+l60+-+demo+page++-+static',
                'brand awareness - may 21, 2021',
                'fb_oohtest_lal_june2021',
                'fb_oohtest_lal_june2021 - version c',
                'ooh+test+ad+set')
            then 'worldwide'
        else 'not_matched'
    end as campaign_region,
    com.ad,
    com.keyword,
    com.place,
    com.demo_form_submitted,
    com.demo_booked,
    com.demo_completed,
    com.demo_converted,
    com.demo_closed
from
    combined com
    left join {{ ref('salesforce_model') }} sml
        on com.lead_id = sml.lead_id
    left join opp_accounts smo
        on com.opportunity_id = smo.opportunity_id
    left join google_ids gi
        on com.campaign = gi.campaign_id
)

select
    {{ dbt_utils.surrogate_key(['lead_id', 'lead_created_date', 'opportunity_id', 'device', 'country', 'channel', 'campaign', 'ad', 'keyword', 'place']) }} as pk,
    lead_id,
    lead_email,
    lead_name,
    first_name,
    last_name,
    industry,
    job_title,
    lead_country_code,
    country_name,
    account_region,
    no_of_contractors,
    company_name,
    company_website,
    company_size,
    lead_phone_number,
    lead_phone_number_int,
    status,
    unqualified_reason,
    lead_source,
    lead_source_details,
    lead_owner,
    partner_ref_code,
    inbound_product_interest,
    lead_created_date,
    first_demo_date,
    no_show_date,
    is_converted,
    converted_date,
    stage_name,
    opportunity_id,
    account_id,
    is_heap_joined,
    device,
    country,
    channel,
    campaign,
    campaign_region,
    ad,
    keyword,
    place,
    demo_form_submitted,
    demo_booked,
    demo_completed,
    demo_converted,
    demo_closed
from base
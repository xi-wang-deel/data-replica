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
        sfdc_campaign,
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
        sfdc_campaign,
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
        demo_form_submitted,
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
        sfdc_campaign,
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
        sfdc_campaign,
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
    com.sfdc_campaign,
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
    coalesce(c.campaign_region, 'not-matched') as campaign_region,
    c.campaign_tier,
    coalesce(c.campaign_type, 'not-matched') as campaign_type,
    coalesce(c.campaign_group, 'not-matched') as campaign_group,
    coalesce(c.ad_type, 'not-matched') as ad_type,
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
    left join {{ ref('dim_campaign') }} as c
        on c.campaign_name = coalesce(gi.campaign_name, com.campaign)
        and c.channel = com.channel
)

select
    {{ dbt_utils.surrogate_key(['lead_id', 'lead_created_date', 'opportunity_id', 'device', 'country', 'channel', 'campaign', 'ad', 'keyword', 'place']) }} as pk,
    b.lead_id,
    b.lead_email,
    b.lead_name,
    b.first_name,
    b.last_name,
    b.industry,
    b.job_title,
    b.lead_country_code,
    b.country_name,
    coalesce(b.campaign_tier, rt.tier) as tier,
    b.account_region,
    b.no_of_contractors,
    b.company_name,
    b.company_website,
    b.company_size,
    b.lead_phone_number,
    b.lead_phone_number_int,
    b.status,
    b.unqualified_reason,
    b.lead_source,
    b.lead_source_details,
    b.lead_owner,
    b.partner_ref_code,
    b.inbound_product_interest,
    b.sfdc_campaign,
    b.lead_created_date,
    b.first_demo_date,
    b.no_show_date,
    b.is_converted,
    b.converted_date,
    b.stage_name,
    b.opportunity_id,
    b.account_id,
    b.is_heap_joined,
    b.device,
    b.country,
    b.channel,
    b.campaign,
    b.campaign_region,
    b.campaign_type,
    b.campaign_group,
    b.ad_type,
    b.ad,
    b.keyword,
    b.place,
    b.demo_form_submitted,
    b.demo_booked,
    b.demo_completed,
    b.demo_converted,
    b.demo_closed
from base b
left join --raw.google_sheets.dim_region_tiers rt
    {{ source('google_sheets','dim_region_tiers') }} as rt
    on b.lead_country_code = rt.country_alpha_2
    and b.campaign_region = rt.region
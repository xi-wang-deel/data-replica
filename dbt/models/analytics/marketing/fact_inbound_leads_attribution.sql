{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with fact_inbound_leads as (
    select
        id,
        email,
        name,
        first_name,
        last_name,
        industry,
        job_title,
        country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        phone_number,
        phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        partner_ref_code,
        owner_id,
        inbound_product_interest,
        sfdc_campaign,
        created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        opp_stage_name,
        opportunity_id,
        is_heap_joined,
        device_first_touch,
        device_last_touch,
        country_first_touch,
        country_last_touch,
        channel_group_first_touch,
        channel_group_last_touch,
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
        object_created,
        demo_booked,
        demo_completed,
        converted_to_opp,
        opp_closed_won,
        revenue
    from --analytics.dbt_marketing.fact_inbound_leads
        {{ ref('fact_inbound_leads') }}
),

combined as (
    select
        id,
        email,
        name,
        first_name,
        last_name,
        industry,
        job_title,
        country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        phone_number,
        phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        partner_ref_code,
        owner_id,
        inbound_product_interest,
        sfdc_campaign,
        created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        opp_stage_name,
        opportunity_id,
        is_heap_joined,
        device_first_touch as device,
        country_first_touch as country,
        channel_group_first_touch as channel_group,
        channel_first_touch as channel,
        campaign_first_touch as campaign,
        ad_first_touch as ad,
        keyword_first_touch as keyword,
        place_first_touch as place,
        object_created,
        demo_booked,
        demo_completed,
        converted_to_opp,
        opp_closed_won,
        revenue
    from fact_inbound_leads
    where to_split = 0
    union all
    select
        id,
        email,
        name,
        first_name,
        last_name,
        industry,
        job_title,
        country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        phone_number,
        phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        partner_ref_code,
        owner_id,
        inbound_product_interest,
        sfdc_campaign,
        created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        opp_stage_name,
        opportunity_id,
        is_heap_joined,
        device_first_touch as device,
        country_first_touch as country,
        channel_group_first_touch as channel_group,
        channel_first_touch as channel,
        campaign_first_touch as campaign,
        ad_first_touch as ad,
        keyword_first_touch as keyword,
        place_first_touch as place,
        object_created * 0.5 as object_created,
        demo_booked * 0.5 as demo_booked,
        demo_completed * 0.5 as demo_completed,
        converted_to_opp * 0.5 as converted_to_opp,
        opp_closed_won * 0.5 as opp_closed_won,
        revenue * 0.5 as revenue
    from fact_inbound_leads
    where to_split = 1
    union all
    select
        id,
        email,
        name,
        first_name,
        last_name,
        industry,
        job_title,
        country_code,
        country_name,
        account_region,
        no_of_contractors,
        company_name,
        company_website,
        company_size,
        phone_number,
        phone_number_int,
        status,
        unqualified_reason,
        lead_source,
        lead_source_details,
        partner_ref_code,
        owner_id,
        inbound_product_interest,
        sfdc_campaign,
        created_date,
        first_demo_date,
        no_show_date,
        is_converted,
        converted_date,
        opp_stage_name,
        opportunity_id,
        is_heap_joined,
        device_last_touch as device,
        country_last_touch as country,
        channel_group_last_touch as channel_group,
        channel_last_touch as channel,
        campaign_last_touch as campaign,
        ad_last_touch as ad,
        keyword_last_touch as keyword,
        place_last_touch as place,
        object_created * 0.5 as object_created,
        demo_booked * 0.5 as demo_booked,
        demo_completed * 0.5 as demo_completed,
        converted_to_opp * 0.5 as converted_to_opp,
        opp_closed_won * 0.5 as opp_closed_won,
        revenue * 0.5 as revenue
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
    com.id,
    com.email,
    com.name,
    com.first_name,
    com.last_name,
    com.industry,
    com.job_title,
    com.country_code,
    com.country_name,
    com.account_region,
    com.no_of_contractors,
    com.company_name,
    com.company_website,
    com.company_size,
    com.phone_number,
    com.phone_number_int,
    com.status,
    com.unqualified_reason,
    com.lead_source,
    com.lead_source_details,
    com.partner_ref_code,
    com.owner_id,
    com.inbound_product_interest,
    com.sfdc_campaign,
    com.created_date,
    com.first_demo_date,
    com.no_show_date,
    com.is_converted,
    com.converted_date,
    com.opp_stage_name,
    com.opportunity_id,
    coalesce(smo.account_id, sml.account_id) as account_id,
    com.is_heap_joined,
    com.device,
    com.country,
    com.channel_group,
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
    com.object_created,
    com.demo_booked,
    com.demo_completed,
    com.converted_to_opp,
    com.opp_closed_won,
    com.revenue
from
    combined com
    left join {{ ref('salesforce_model') }} sml
        on com.id = sml.lead_id
    left join opp_accounts smo
        on com.opportunity_id = smo.opportunity_id
    left join google_ids gi
        on com.campaign = gi.campaign_id
    left join {{ ref('dim_campaign') }} as c
        on c.campaign_name = coalesce(gi.campaign_name, com.campaign)
        and c.channel = com.channel
)

select
    {{ dbt_utils.surrogate_key(['id', 'created_date', 'opportunity_id', 'device', 'country', 'channel', 'campaign', 'ad', 'keyword', 'place']) }} as pk,
    b.id,
    b.email,
    b.name,
    b.first_name,
    b.last_name,
    b.industry,
    b.job_title,
    b.country_code,
    b.country_name,
    rt.region_tier as tier,
    b.account_region,
    b.no_of_contractors,
    b.company_name,
    b.company_website,
    b.company_size,
    b.phone_number,
    b.phone_number_int,
    b.status,
    b.unqualified_reason,
    b.lead_source,
    b.lead_source_details,
    b.partner_ref_code,
    b.owner_id,
    b.inbound_product_interest,
    b.sfdc_campaign,
    b.created_date,
    b.first_demo_date,
    b.no_show_date,
    b.is_converted,
    b.converted_date,
    b.opp_stage_name,
    b.opportunity_id,
    b.account_id,
    b.is_heap_joined,
    b.device,
    b.country,
    b.channel_group,
    b.channel,
    b.campaign,
    ifnull(iff(b.campaign_region = 'not-matched', c.deel_region, b.campaign_region), 'not-matched') as campaign_region,
    b.campaign_type,
    b.campaign_group,
    b.ad_type,
    b.ad,
    b.keyword,
    b.place,
    b.object_created,
    b.demo_booked,
    b.demo_completed,
    b.converted_to_opp,
    b.opp_closed_won,
    b.revenue
from base b
left join --analytics.dbt.dim_country as c
    {{ ref('dim_country') }} as c
    on b.country_code = c.alpha_2
left join --raw.google_sheets.dim_region_tiers rt
    {{ source('google_sheets','dim_region_tiers') }} as rt
    on c.name = rt.country_name
    and c.deel_region = rt.deel_region
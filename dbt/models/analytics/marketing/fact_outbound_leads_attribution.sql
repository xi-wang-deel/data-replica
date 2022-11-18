{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with fact_outbound_leads as (
    select
        id,
        email,
        name,
        first_name,
        last_name,
        industry,
        job_title,
        country_code,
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
        owner_id,
        partner_ref_code,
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
        opp_closed_won
    from --analytics.dbt_marketing.fact_outbound_leads
        {{ ref('fact_outbound_leads') }}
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
        owner_id,
        partner_ref_code,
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
        opp_closed_won
    from fact_outbound_leads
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
        owner_id,
        partner_ref_code,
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
        opp_closed_won * 0.5 as opp_closed_won
    from fact_outbound_leads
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
        owner_id,
        partner_ref_code,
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
        opp_closed_won * 0.5 as opp_closed_won
    from fact_outbound_leads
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
    com.owner_id,
    com.partner_ref_code,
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
    com.opp_closed_won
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
    id,
    email,
    name,
    first_name,
    last_name,
    industry,
    job_title,
    country_code,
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
    owner_id,
    partner_ref_code,
    created_date,
    first_demo_date,
    no_show_date,
    is_converted,
    converted_date,
    opp_stage_name,
    opportunity_id,
    account_id,
    is_heap_joined,
    device,
    country,
    channel_group,
    channel,
    campaign,
    campaign_region,
    campaign_type,
    campaign_group,
    ad_type,
    ad,
    keyword,
    place,
    object_created,
    demo_booked,
    demo_completed,
    converted_to_opp,
    opp_closed_won
from base
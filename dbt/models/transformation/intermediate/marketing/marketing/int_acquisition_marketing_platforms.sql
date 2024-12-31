-- int_acquisition_marketing_platforms

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

-- Import CTEs
with date_base as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

paid_platforms as (
    select * from {{ ref('int_paid_platforms') }}
    -- LinkedIn provides free spend quotas (where costs are reported by the API but not actually billed). These are excluded to ensure accurate cost-to-budget comparisons.
    where is_free_spend = false
),

website_sessions as (
    select * from {{ ref('int_sessions_daily') }}
),

search_console as (
    select * from {{ ref('int_search_console_google') }}
),

hubspot_marketing_emails as (
    select * from {{ ref('int_marketing_emails') }}
    where traffic_source = 'hubspot'
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

-- Aggregate platform stats on the model's grain
paid_platforms_programs as (
    select
        pp.traffic_date as reporting_date,
        coalesce(mc.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        pp.marketing_program,
        pp.marketing_team,
        coalesce(lower(pp.platform_source), 'no_traffic_source_attributed') as traffic_source,
        -- get the ad-level BU if available. if not, fall back to the campaign-level BU.
        coalesce(
            nullif(pp.business_unit, 'no_business_unit_attributed'),
            mc.business_unit,
            'no_business_unit_attributed'
        ) as business_unit,
        -- get the ad-level product code if available. if not, fall back to the campaign-level product code.
        coalesce(
            nullif(pp.primary_product_code, 'no_primary_product_attributed'),
            mc.primary_product_code,
            'no_primary_product_attributed'
        ) as primary_product_code,
        coalesce(mc.company_size, 'no_segment_attributed') as segment,
        pp.region,
        pp.sub_region,
        coalesce(pp.iso_country_code_2, 'no_country_attributed') as country_code,
        coalesce(pp.campaign_join_key, 'no_campaign_attributed') as campaign_join_key,
        coalesce(pp.ad_name, 'no_ad_attributed') as ad_name,
        sum(pp.num_clicks) as clicks,
        sum(pp.num_impressions) as impressions,
        sum(pp.cost) as cost,
        sum(pp.num_platform_engagements) as platform_engagements,
        sum(pp.num_platform_form_submissions) as platform_form_submissions,
        sum(pp.num_platform_calculate_conversions) as platform_calculate_conversions,
        sum(pp.num_platform_video_views) as platform_video_views,
        sum(pp.num_platform_video_views_75) as platform_video_views_75,
        sum(pp.num_attendees) as attendees,
        sum(pp.num_events) as events,
        sum(pp.num_downloads) as downloads
    from
        paid_platforms as pp
        left join marketing_campaigns as mc
            on
                pp.platform_source = mc.utm_source
                and pp.campaign_join_key = mc.campaign_join_key
                and pp.marketing_program = mc.marketing_program
    group by all
),

-- Add unique key
paid_platforms_programs_with_key as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region', 'country_code',
            'campaign_join_key', 'ad_name']) }} as unique_key
    from paid_platforms_programs
),

-- Aggregate website session stats from Amplitude on the model's grain
website_sessions_metrics as (
    select
        event_date as reporting_date,
        'awareness' as funnel_stage,
        marketing_program,
        marketing_team,
        'no_traffic_source_attributed' as traffic_source,
        business_unit,
        primary_product_code,
        account_owner_segment as segment,
        region,
        sub_region,
        'no_country_attributed' as country_code,
        'no_campaign_attributed' as campaign_join_key,
        'no_ad_attributed' as ad_name,
        {{ dbt_utils.generate_surrogate_key(['event_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'business_unit', 'primary_product_code', 'account_owner_segment', 'region', 'sub_region', 'country_code',
            'campaign_join_key', 'ad_name']) }} as unique_key,
        count(distinct session_id) as website_sessions,
        count(distinct case when is_user_session then session_id end) as user_sessions,
        count(distinct case when has_demo_booking then session_id end) as demo_booked_sessions,
        count(distinct case when has_call_booking then session_id end) as call_booked_sessions,
        count(distinct case when has_resource_download then session_id end) as resource_download_sessions
    from website_sessions
    group by all
),

-- Aggregate search console stats from Google on the model's grain
search_console_metrics as (
    select
        traffic_date as reporting_date,
        'no_funnel_stage_attributed' as funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        'no_segment_attributed' as segment,
        region,
        sub_region,
        country_code,
        'no_campaign_attributed' as campaign_join_key,
        'no_ad_attributed' as ad_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region', 'country_code',
            'campaign_join_key', 'ad_name']) }} as unique_key,
        sum(num_organic_clicks) as organic_clicks,
        sum(num_organic_impressions) as organic_impressions
    from search_console
    group by all
),

-- Get marketing emails stats from Hubspot on the model's grain
marketing_email_metrics as (
    select
        traffic_date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        'no_sub_region_attributed' as sub_region,
        country_code,
        campaign_join_key,
        'no_ad_attributed' as ad_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region', 'country_code',
            'campaign_join_key', 'ad_name']) }} as unique_key,
        emails_sent,
        emails_opened,
        emails_clicked,
        emails_delivered,
        emails_unsubscribed
    from hubspot_marketing_emails
    group by all
),

-- Unify date ranges for each source
ranges_unioned as (
    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from paid_platforms_programs_with_key
    group by all

    union all

    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from website_sessions_metrics
    group by all

    union all

    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from search_console_metrics
    group by all

    union all

    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from marketing_email_metrics
    group by all
),

-- Extract start/end date for each combination
ranges as (
    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.business_unit', 'r.primary_product_code', 'r.segment', 'r.region', 'r.sub_region',
            'r.country_code', 'r.campaign_join_key', 'r.ad_name']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.segment', 'r.region', 'r.sub_region', 'r.country_code', 'r.campaign_join_key',
            'r.ad_name']) }} as unique_key_wo_product,
        d.date,
        r.funnel_stage,
        r.marketing_program,
        r.marketing_team,
        r.traffic_source,
        r.business_unit,
        r.primary_product_code,
        r.segment,
        r.region,
        r.sub_region,
        r.country_code,
        r.campaign_join_key,
        r.ad_name
    from
        date_base as d
        inner join ranges as r
            on d.date::date between r.start_date::date and r.end_date::date
),

final as (
    select
        ds.unique_key,
        ds.unique_key_wo_product,
        ds.date as reporting_date,
        ds.funnel_stage,
        ds.marketing_program,
        ds.marketing_team,
        ds.traffic_source,
        ds.business_unit,
        ds.primary_product_code,
        ds.segment,
        ds.region,
        ds.sub_region,
        ds.country_code,
        ds.campaign_join_key,
        ds.ad_name,
        pp.impressions,
        pp.clicks,
        pp.cost,
        pp.platform_engagements,
        pp.platform_form_submissions,
        pp.platform_calculate_conversions,
        pp.platform_video_views,
        pp.platform_video_views_75,
        pp.attendees,
        pp.events,
        pp.downloads,
        wsm.website_sessions,
        wsm.user_sessions,
        wsm.demo_booked_sessions,
        wsm.call_booked_sessions,
        wsm.resource_download_sessions,
        scm.organic_clicks,
        scm.organic_impressions,
        mem.emails_sent,
        mem.emails_opened,
        mem.emails_clicked,
        mem.emails_delivered,
        mem.emails_unsubscribed
    from
        date_spine as ds
        left join paid_platforms_programs_with_key as pp
            on ds.unique_key = pp.unique_key
        left join website_sessions_metrics as wsm
            on ds.unique_key = wsm.unique_key
        left join search_console_metrics as scm
            on ds.unique_key = scm.unique_key
        left join marketing_email_metrics as mem
            on ds.unique_key = mem.unique_key
)

select * from final

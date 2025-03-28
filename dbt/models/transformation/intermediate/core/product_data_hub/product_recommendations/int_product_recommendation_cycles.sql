-- int_product_recommendation_cycles.sql
{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
  )
}}


-- There are 3 sources of recommendations. 1: Marketing Banners,  2: Widget Solutions (Golden Deel), 3: Recommendation engine.

-- Source 1: Get marketing banners shown to the customers in the client dashboard from Braze
with marketing_banners_base as (
    -- Get the impression count per each marketing banner
    select
        date_trunc('day', date(imp.impression_time)) as saved_date,
        r.organization_id,
        regexp_replace(regexp_replace(cn.campaign_name, '^.*recommendation engine: ', ''), '_asset.*', '') as campaign_name_trimmed,
        case
            when campaign_name_trimmed = 'deel ai' then 'deel_ai'
            when campaign_name_trimmed = 'deel it' then 'deel_it'
            else campaign_name_trimmed
        end as product,
        imp.impression_id,
        null as click_id
    from {{ ref('stg_braze__contentcard_impression') }} as imp
        left join {{ ref('stg_braze__campaign_names') }} as cn
            on imp.campaign_id = cn.campaign_id
        left join {{ ref('int_profile') }} as p
            on imp.external_user_id = p.user_id
        left join {{ ref('stg_deel_public__organization_profiles') }} as r
            on p.profile_id = r.profile_id
    where
        lower(cn.campaign_name) like 'recommendation engine:%'
        and r.organization_id is not null

    -- Get the click count per each marketing banner
    union all
    select
        date_trunc('day', date(click.click_time)) as saved_date,
        r.organization_id,
        regexp_replace(regexp_replace(cn.campaign_name, '^.*recommendation engine: ', ''), '_asset.*', '') as campaign_name_trimmed,
        case
            when campaign_name_trimmed = 'deel ai' then 'deel_ai'
            else campaign_name_trimmed
        end as product,
        null as impression_id,
        click.click_id
    from {{ ref('stg_braze__contentcard_click') }} as click
        left join {{ ref('stg_braze__campaign_names') }} as cn
            on click.campaign_id = cn.campaign_id
        left join {{ ref('int_profile') }} as p
            on click.external_user_id = p.user_id
        left join {{ ref('stg_deel_public__organization_profiles') }} as r
            on p.profile_id = r.profile_id
    where
        lower(cn.campaign_name) like 'recommendation engine:%'
        and r.organization_id is not null
),

marketing_banners as (
    select
        saved_date,
        organization_id,
        product,
        count(impression_id) as impression_count,
        count(click_id) as click_count
    from marketing_banners_base
    group by all
),

-- Source 2: Getting Tailored Widget Solutions shown to the clients.
widget_solutions_base as (
    select
        event_at,
        event_uuid,
        event_category,
        event_action,
        organization_id,
        product_key as product
    from {{ ref('stg_amplitude__events') }}
    where
        event_product = 'Golden Deel'
        and not is_deel_internal
        and not is_product_adopted
        and product_key is not null -- this key was added on 2025-03-18
),

widget_solutions as (
    select
        date_trunc('day', event_at) as saved_date,
        organization_id,
        product,
        count(case when event_action = 'Recommended Product Visible' then event_uuid end) as impression_count,
        count(case when event_category = 'click' then event_uuid end) as click_count
    from widget_solutions_base
    group by all
),

-- Union the 3 sources of recommendations together
union_recommendation_sources as (
    -- Source 1: Marketing Banners
    select
        saved_date,
        organization_id::text as organization_id,
        product,
        null as rank,
        'marketing_banners' as recommendation_channel,
        impression_count,
        click_count
    from marketing_banners
    union all
    -- Source 2: Widget Solutions Tailored 
    select
        saved_date,
        organization_id as organization_id,
        product,
        null as rank,
        'widget_solutions_tailored' as recommendation_channel,
        impression_count,
        click_count
    from widget_solutions
    union all
    -- Source 3: Recommendation engine 
    select
        saved_date::date as saved_date,
        organization_id::text as organization_id,
        product,
        rank,
        'recommendation_engine' as recommendation_channel,
        null as impression_count,
        null as click_count
    from {{ ref('stg_data_science_deel__organization_product_recommendations_top5_daily') }}
),

-- Group recommendations into intervals based on their occurrence
recommendation_intervals as (
    select
        organization_id,
        product,
        rank,
        impression_count,
        click_count,
        saved_date,
        recommendation_channel,
        datediff('day', '2024-11-01', saved_date) - row_number() over (
            partition by organization_id, product, recommendation_channel
            order by saved_date
        ) as interval_group -- creates interval groups based on recommendation sequence
    from union_recommendation_sources
),

-- Aggregate recommendations based on interval groups
grouped_recommendations as (
    select
        organization_id,
        product,
        interval_group,
        recommendation_channel,
        avg(rank) as avg_recommendation_rank,
        sum(impression_count) as impression_count,
        sum(click_count) as click_count,
        count(distinct saved_date) as recommendation_count,
        min(saved_date) as first_recommendation_date,
        max(saved_date) as last_recommendation_date
    from recommendation_intervals
    group by all
),

-- Assign a sequential cycle number to each recommendation period
recommendation_cycles as (
    select
        row_number() over (partition by organization_id, product, recommendation_channel order by first_recommendation_date) as cycle_number,
        organization_id,
        product,
        recommendation_channel,
        avg_recommendation_rank,
        impression_count,
        click_count,
        recommendation_count,
        first_recommendation_date,
        last_recommendation_date
    from grouped_recommendations
)

select
    {{ dbt_utils.generate_surrogate_key(['cycle_number', 'organization_id', 'product', 'recommendation_channel']) }} as unique_key,
    *
from recommendation_cycles

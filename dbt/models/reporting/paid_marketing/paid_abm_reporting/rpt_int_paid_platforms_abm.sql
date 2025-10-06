-- rpt_int_paid_platforms_abm

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['daily']
  ) }}

with linkedin_campaign_stats as (
    select * from {{ ref('stg_paid_platforms__funnel_data_linkedin_account_breakdown') }}
),

demandbase_campaign_stats as (
    select * from {{ ref('stg_paid_platforms__paid_platforms_manual_inputs_demandbase_account_breakdown') }}
),

stackadapt_campaign_stats as (
    select * from {{ ref('stg_paid_platforms__stackadapt_account_breakdown') }}
),

linkedin_account_data as (
    select
        traffic_date,
        campaign_id,
        campaign_name,
        account_id,
        account_name,
        platform_source,
        sum(num_engagements) as num_engagements,
        sum(num_clicks) as num_clicks,
        sum(num_lp_clicks) as num_lp_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from linkedin_campaign_stats
    where traffic_date is not null
    group by all
),

demandbase_account_data as (
    select
        traffic_date,
        null as campaign_id,
        campaign_name,
        account_id,
        account_name,
        platform_source,
        null as num_engagements,
        sum(num_clicks) as num_clicks,
        null as num_lp_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from demandbase_campaign_stats
    group by all
),

stackadapt_account_data as (
    select
        traffic_date,
        null as campaign_id,
        campaign_name,
        null as account_id,
        account_name,
        platform_source,
        null as num_engagements,
        null as num_clicks,
        null as num_lp_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from stackadapt_campaign_stats
    group by all
),

platform_data_unioned as (
    select * from linkedin_account_data

    union all

    select * from demandbase_account_data

    union all

    select * from stackadapt_account_data
),

platform_data_agg as (
    select
        traffic_date as reporting_date,
        campaign_name as campaign_join_key,
        account_name,
        platform_source as traffic_source,
        'abm' as marketing_program,
        sum(num_engagements) as num_engagements,
        sum(num_clicks) as num_clicks,
        sum(num_lp_clicks) as num_lp_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from platform_data_unioned
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'marketing_program', 'traffic_source', 'campaign_join_key', 'account_name']) }} as unique_key,
        *
    from platform_data_agg
)

select * from final

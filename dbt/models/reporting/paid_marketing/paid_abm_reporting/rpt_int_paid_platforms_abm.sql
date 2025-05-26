-- rpt_int_paid_platforms_abm

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['daily']
  ) }}

with linkedin_account_data as (
    select
        traffic_date,
        campaign_id,
        campaign_name,
        account_id,
        account_name,
        platform_source,
        num_engagements,
        num_clicks,
        num_lp_clicks,
        num_impressions,
        cost
    from {{ ref('rpt_int_paid_platforms_linkedin_account_breakdown') }}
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
        num_clicks,
        null as num_lp_clicks,
        num_impressions,
        cost
    from {{ ref('rpt_int_paid_platforms_demandbase_account_breakdown') }}
),

platform_data_unioned as (
    select * from linkedin_account_data

    union all

    select * from demandbase_account_data
),

platform_data_agg as (
    select
        traffic_date as reporting_date,
        lower(campaign_name) as campaign_join_key,
        lower(account_name) as account_name,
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

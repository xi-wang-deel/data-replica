-- rpt_int_paid_platforms_abm.sql

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
  ) }}

with linkedin_company_data as (
    select * from {{ ref('rpt_int_paid_platforms_linkedin_company_breakdown') }}
),

platform_data_unioned as (
    select * from linkedin_company_data
),

platform_data_agg as (
    select
        traffic_date,
        lower(campaign_name) as campaign_name,
        lower(company_name) as company_name,
        platform_source,
        platform_medium,
        sum(num_clicks) as num_clicks,
        sum(num_lp_clicks) as num_lp_clicks,
        sum(num_impressions) as num_impressions,
        sum(cost) as cost
    from platform_data_unioned
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'platform_source',
                                    'platform_medium',
                                    'campaign_name',
                                    'company_name'
                                    ]
                                      ) }} as date_campaign_company_id,
        *
    from platform_data_agg
)

select * from final

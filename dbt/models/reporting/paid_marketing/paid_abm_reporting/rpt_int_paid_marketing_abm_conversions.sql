--rpt_int_paid_marketing_abm_conversions.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with attribution as (
    select * from {{ ref('int_attribution') }}
),

aggregated as (
    select
        touched_at::date as touched_date,
        utm_medium,
        utm_source,
        lower(prospect_company) as prospect_company,
        lower(utm_campaign) as utm_campaign,
        count(touchpoint_id) as num_touchpoints,
        sum(prospect_multiplier) as num_prospects,
        sum(prospect_multiplier * marketing_qualified) as num_marketing_qualified,
        sum(prospect_multiplier * sales_ready) as num_sales_ready,
        sum(prospect_multiplier * demo_occurred) as num_demo_occurred,
        sum(prospect_multiplier * sales_working) as num_sales_working,
        sum(downloads) as num_downloads,

        sum(opportunity_multiplier) as num_opportinities,
        sum(opportunity_multiplier * sales_qualified) as num_sales_qualified,
        sum(opportunity_multiplier * qualified_meeting) as num_qualified_meeting,
        sum(opportunity_multiplier * closed_won) as num_closed_won,
        sum(opportunity_multiplier * pipeline_arr_generated) as pipeline_arr_generated,
        sum(opportunity_multiplier * pipeline_arr_open) as pipeline_arr_open,
        sum(opportunity_multiplier * closed_won_arr_forecast) as closed_won_arr_forecast,
        sum(opportunity_multiplier * realized_revenue) as realized_revenue,
        sum(opportunity_multiplier * estimated_sqo_arr_forecast) as estimated_sqo_arr_forecast
    from
        attribution
    where
        utm_source = 'linkedin'
        and utm_medium = 'paid-social'
        and prospect_company not in ('[not provided]', 'NA', 'N/A', '-')
        and lower(utm_campaign) like '%abm%'
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['touched_date',
                                    'utm_source',
                                    'utm_medium',
                                    'utm_campaign',
                                    'prospect_company'
                                    ]
                                    ) }} as date_campaign_account_id,
        *
    from aggregated
)

select * from final

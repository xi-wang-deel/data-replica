--int_paid_marketing_paid_search_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['daily'],
    enabled = False
) }}

with attribution as (
    select * from {{ ref('int_attribution') }}
),

aggregated as (
    select
        attribution.touched_at::date as touched_date,
        attribution.utm_medium,
        attribution.utm_source,
        lower(attribution.utm_term) as utm_term,
        lower(attribution.utm_campaign) as utm_campaign,
        count(attribution.touchpoint_id) as num_touchpoints,
        sum(attribution.prospect_multiplier) as num_prospects,
        sum(attribution.prospect_multiplier * attribution.sales_ready) as num_sales_ready,
        sum(attribution.prospect_multiplier * attribution.marketing_qualified) as num_marketing_qualified,
        sum(attribution.prospect_multiplier * attribution.demo_occurred) as num_demo_occurred,
        sum(attribution.prospect_multiplier * attribution.sales_working) as num_sales_working,
        sum(attribution.downloads) as num_downloads,
        sum(attribution.opportunity_multiplier * attribution.sales_qualified) as num_sales_qualified,
        sum(attribution.opportunity_multiplier * attribution.closed_won) as num_closed_won,
        sum(attribution.opportunity_multiplier * attribution.estimated_sqo_arr_forecast) as estimated_sqo_arr_forecast,
        -- Cohort Metrics
        sum(case
            when datediff(day, attribution.sales_qualified_date, attribution.opportunity_close_date) <= 90
                then attribution.opportunity_multiplier * attribution.closed_won
        end) as num_closed_won_d90
    from
        attribution
    where
        attribution.utm_medium in (
            'paid-search'
        ) --noqa
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['touched_date',
                                    'utm_source',
                                    'utm_campaign',
                                    'utm_term',
                                    ]
                                    ) }} as date_campaign_keyword,
        *
    from aggregated
)

select * from final

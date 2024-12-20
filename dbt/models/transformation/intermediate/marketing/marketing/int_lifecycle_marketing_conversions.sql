-- int_lifecycle_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

-- Get existing biz opps
with attribution as (
    select * from {{ ref('int_tmp_attribution') }}
    where sales_qualified_date is not null
      and opportunity_type_gtm != 'new_logo'
),

metrics as (
    select
        sales_qualified_date::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(utm_campaign, 'no_campaign_attributed') as campaign_join_key,
        sum(sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified,
        sum(closed_won * opportunity_multiplier * product_opportunity_multiplier) as opportunities_closed_won
    from attribution
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date',
                                    'funnel_stage',
                                    'marketing_program',
                                    'marketing_team',
                                    'traffic_source',
                                    'campaign_join_key'
                                    ]
                                    ) }} as unique_key,
        *
    from metrics
)

select * from final

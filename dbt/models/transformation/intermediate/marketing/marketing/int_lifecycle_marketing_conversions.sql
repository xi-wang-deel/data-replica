-- int_lifecycle_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with attribution as (
    select * from {{ ref('int_existing_business_attribution') }}
),

-- get only Braze for the moment!
lifecycle_marketing_programs as (
    select
        utm_medium,
        utm_source,
        campaign_join_key,
        marketing_program,
        marketing_team
    from {{ ref('int_marketing_campaigns') }}
    where
        marketing_program = 'customer_braze_communications'
),

lifecycle_marketing_attribution as (
    select
        a.*,
        amp.marketing_program,
        amp.marketing_team
    from attribution as a
        inner join lifecycle_marketing_programs
            as amp on a.utm_medium = amp.utm_medium
        and a.utm_source = amp.utm_source
        and a.utm_campaign = amp.campaign_join_key
),

metrics as (
    select
        sales_qualified_date,
        marketing_program,
        marketing_team,
        utm_campaign,
        sum(sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as num_sales_qualified,
        sum(closed_won * opportunity_multiplier * product_opportunity_multiplier) as num_closed_won
    from lifecycle_marketing_attribution
    where sales_qualified_date is not null
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['sales_qualified_date',
                                    'utm_campaign',
                                    'marketing_program',
                                    'marketing_team'
                                    ]
                                    ) }} as date_campaign_id,
        *,
        min(sales_qualified_date) over (partition by utm_campaign) as minimum_campaign_sales_qualified_date
    from metrics
)

select * from final

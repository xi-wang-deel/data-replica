-- int_acquisition_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with attribution as (
    select * from {{ ref('int_new_business_attribution') }}
),

-- get only the programs needed
acquisition_marketing_programs as (
    select
        utm_medium,
        utm_source,
        campaign_join_key,
        has_utm_content,
        funnel_stage,
        marketing_program,
        marketing_team
    from {{ ref('int_marketing_campaigns') }}
),

acquisition_marketing_attribution as (
    select
        a.* exclude utm_content,
        iff(amp.has_utm_content = 1, lower(a.utm_content), null) as ad_name,
        coalesce(amp.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(amp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(amp.marketing_team, 'no_marketing_team_attributed') as marketing_team
    from attribution as a
        left join acquisition_marketing_programs
            as amp on a.utm_medium = amp.utm_medium
        and a.utm_source = amp.utm_source
        and a.utm_campaign = amp.campaign_join_key
),

with_metrics as (
    select
        sales_qualified_date::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        utm_source as traffic_source,
        lower(utm_campaign) as campaign_join_key,
        account_country_iso_code as country_code,
        ad_name,
        business_unit,
        primary_product_code,
        opportunity_owner_region as region,
        opportunity_owner_sub_region as sub_region,
        opportunity_owner_segment as segment,
        -- ensure per-Opportunity-per-Product sums to 1; used in acquisition_marketing_performance_product.
        sum(sales_qualified * opportunity_multiplier) as opportunities_sales_qualified,
        sum(marketing_direct * sales_qualified * opportunity_multiplier) as opportunities_sales_qualified_marketing_direct,
        sum(marketing_influenced * sales_qualified * opportunity_multiplier) as opportunities_sales_qualified_marketing_influenced,
        sum(closed_won * opportunity_multiplier) as opportunities_closed_won,
        sum(marketing_direct * closed_won * opportunity_multiplier) as opportunities_closed_won_marketing_direct,
        sum(marketing_influenced * closed_won * opportunity_multiplier) as opportunities_closed_won_marketing_influenced,
        sum(pipeline_mrr_generated * sales_qualified * opportunity_multiplier) as pipeline_mrr,
        sum(marketing_direct * sales_qualified * pipeline_mrr_generated * opportunity_multiplier)
            as pipeline_mrr_marketing_direct,
        sum(marketing_influenced * sales_qualified * pipeline_mrr_generated * opportunity_multiplier)
            as pipeline_mrr_marketing_influenced,
        sum(estimated_arr_forecast * sales_qualified * opportunity_multiplier) as estimated_arr_forecast,
        sum(marketing_direct * sales_qualified * estimated_arr_forecast * opportunity_multiplier)
            as estimated_arr_forecast_marketing_direct,
        sum(marketing_influenced * sales_qualified * estimated_arr_forecast * opportunity_multiplier)
            as estimated_arr_forecast_marketing_influenced,
        -- this part is to ensure each Opportunity totals to 1 when product dimension is excluded; used in acquisition_marketing_performance.
        sum(sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified_for_total,
        sum(marketing_direct * sales_qualified * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_direct_for_total,
        sum(marketing_influenced * sales_qualified * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_influenced_for_total,
        sum(closed_won * opportunity_multiplier * product_opportunity_multiplier) as opportunities_closed_won_for_total,
        sum(marketing_direct * closed_won * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_closed_won_marketing_direct_for_total,
        sum(marketing_influenced * closed_won * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_closed_won_marketing_influenced_for_total
    from acquisition_marketing_attribution
    where sales_qualified_date is not null
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date',
                                    'funnel_stage',
                                    'marketing_program',
                                    'marketing_team',
                                    'traffic_source',
                                    'business_unit',
                                    'primary_product_code',
                                    'segment',
                                    'region',
                                    'sub_region',
                                    'country_code',
                                    'campaign_join_key',
                                    'ad_name'
                                    ]) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['reporting_date',
                                    'funnel_stage',
                                    'marketing_program',
                                    'marketing_team',
                                    'traffic_source',
                                    'segment',
                                    'region',
                                    'sub_region',
                                    'country_code',
                                    'campaign_join_key',
                                    'ad_name'
                                    ]) }} as unique_key_wo_product,
        *
    from with_metrics
)

select * from final

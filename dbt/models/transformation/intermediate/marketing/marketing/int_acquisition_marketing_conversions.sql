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
        marketing_program,
        marketing_team
    from {{ ref('int_marketing_campaigns') }}
    where
        marketing_program in
        ('paid_brand_search', 'paid_social', 'paid_search', 'paid_other', 'listicle_leadbuy_listing', 'prospect_email', 'event')
),

acquisition_marketing_attribution as (
    select
        a.* exclude utm_content,
        iff(amp.has_utm_content = 1, lower(a.utm_content), null) as utm_content,
        amp.marketing_program,
        amp.marketing_team
    from attribution as a
        inner join acquisition_marketing_programs
            as amp on a.utm_medium = amp.utm_medium
        and a.utm_source = amp.utm_source
        and a.utm_campaign = amp.campaign_join_key
),

with_metrics as (
    select
        touched_at::date as report_date,
        marketing_program,
        marketing_team,
        lower(utm_campaign) as utm_campaign,
        account_country_iso_code as iso_country_code_2,
        utm_content,
        primary_product_code,
        account_owner_sub_region as sub_region,
        account_owner_segment as segment,
        count(distinct touchpoint_id) as num_touchpoints,
        -- sum at account level should be 1
        sum(accounts_sales_ready * account_multiplier) as num_sales_ready_accounts,
        sum(accounts_sales_working * account_multiplier) as num_sales_working_accounts,
        sum(accounts_demo_occurred * account_multiplier) as num_demo_occurred_accounts,
        sum(accounts_marketing_qualified * account_multiplier) as num_marketing_qualified_accounts,
        null as num_sales_qualified,
        null as num_marketing_direct_sqo,
        null as num_marketing_influenced_sqo,
        null as num_closed_won,
        null as num_marketing_direct_closed_won,
        null as num_marketing_influenced_closed_won,
        null as pipeline_mrr_sales_qualified,
        null as pipeline_mrr_marketing_direct_sqo,
        null as pipeline_mrr_marketing_influenced_sqo,
        null as estimated_arr_forecast_sales_qualified,
        null as estimated_arr_forecast_marketing_direct_sqo,
        null as estimated_arr_forecast_marketing_influenced_sqo,
        null as num_sales_qualified_for_total,
        null as num_marketing_direct_sqo_for_total,
        null as num_marketing_influenced_sqo_for_total,
        null as num_closed_won_for_total,
        null as num_marketing_direct_closed_won_for_total,
        null as num_marketing_influenced_closed_won_for_total
    from acquisition_marketing_attribution
    group by all

    union all

    select
        sales_qualified_date::date as report_date,
        marketing_program,
        marketing_team,
        lower(utm_campaign) as utm_campaign,
        account_country_iso_code as iso_country_code_2,
        utm_content,
        primary_product_code,
        opportunity_owner_sub_region as sub_region,
        opportunity_owner_segment as segment,
        null as num_touchpoints,
        null as num_sales_ready_accounts,
        null as num_sales_working_accounts,
        null as num_demo_occurred_accounts,
        null as num_marketing_qualified_accounts,
        -- ensure per-Opportunity-per-Product sums to 1; used in acquisition_marketing_performance_product.
        sum(sales_qualified * opportunity_multiplier) as num_sales_qualified,
        sum(is_marketing_direct * sales_qualified * opportunity_multiplier) as num_marketing_direct_sqo,
        sum(is_marketing_influenced * sales_qualified * opportunity_multiplier) as num_marketing_influenced_sqo,
        sum(closed_won * opportunity_multiplier) as num_closed_won,
        sum(is_marketing_direct * closed_won * opportunity_multiplier) as num_marketing_direct_closed_won,
        sum(is_marketing_influenced * closed_won * opportunity_multiplier) as num_marketing_influenced_closed_won,
        sum(pipeline_mrr_generated * sales_qualified * opportunity_multiplier) as pipeline_mrr_sales_qualified,
        sum(is_marketing_direct * sales_qualified * pipeline_mrr_generated * opportunity_multiplier)
            as pipeline_mrr_marketing_direct_sqo,
        sum(is_marketing_influenced * sales_qualified * pipeline_mrr_generated * opportunity_multiplier)
            as pipeline_mrr_marketing_influenced_sqo,
        sum(estimated_arr_forecast * sales_qualified * opportunity_multiplier) as estimated_arr_forecast_sales_qualified,
        sum(is_marketing_direct * sales_qualified * estimated_arr_forecast * opportunity_multiplier)
            as estimated_arr_forecast_marketing_direct_sqo,
        sum(is_marketing_influenced * sales_qualified * estimated_arr_forecast * opportunity_multiplier)
            as estimated_arr_forecast_marketing_influenced_sqo,
        -- this part is to ensure each Opportunity totals to 1 when product dimension is excluded; used in acquisition_marketing_performance.
        sum(sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as num_sales_qualified_for_total,
        sum(is_marketing_direct * sales_qualified * opportunity_multiplier * product_opportunity_multiplier)
            as num_marketing_direct_sqo_for_total,
        sum(is_marketing_influenced * sales_qualified * opportunity_multiplier * product_opportunity_multiplier)
            as num_marketing_influenced_sqo_for_total,
        sum(closed_won * opportunity_multiplier * product_opportunity_multiplier) as num_closed_won_for_total,
        sum(is_marketing_direct * closed_won * opportunity_multiplier * product_opportunity_multiplier)
            as num_marketing_direct_closed_won_for_total,
        sum(is_marketing_influenced * closed_won * opportunity_multiplier * product_opportunity_multiplier)
            as num_marketing_influenced_closed_won_for_total
    from acquisition_marketing_attribution
    where sales_qualified_date is not null
    group by all
),

aggregated as (
    select
        report_date,
        marketing_program,
        marketing_team,
        utm_campaign,
        utm_content,
        iso_country_code_2,
        sub_region,
        segment,
        primary_product_code,
        sum(num_touchpoints) as num_touchpoints,
        sum(num_sales_ready_accounts) as num_sales_ready_accounts,
        sum(num_sales_working_accounts) as num_sales_working_accounts,
        sum(num_demo_occurred_accounts) as num_demo_occurred_accounts,
        sum(num_marketing_qualified_accounts) as num_marketing_qualified_accounts,
        sum(num_sales_qualified) as num_sales_qualified,
        sum(num_marketing_direct_sqo) as num_marketing_direct_sqo,
        sum(num_marketing_influenced_sqo) as num_marketing_influenced_sqo,
        sum(num_closed_won) as num_closed_won,
        sum(num_marketing_direct_closed_won) as num_marketing_direct_closed_won,
        sum(num_marketing_influenced_closed_won) as num_marketing_influenced_closed_won,
        sum(pipeline_mrr_sales_qualified) as pipeline_mrr_sales_qualified,
        sum(pipeline_mrr_marketing_direct_sqo) as pipeline_mrr_marketing_direct_sqo,
        sum(pipeline_mrr_marketing_influenced_sqo) as pipeline_mrr_marketing_influenced_sqo,
        sum(estimated_arr_forecast_sales_qualified) as estimated_arr_forecast_sales_qualified,
        sum(estimated_arr_forecast_marketing_direct_sqo) as estimated_arr_forecast_marketing_direct_sqo,
        sum(estimated_arr_forecast_marketing_influenced_sqo) as estimated_arr_forecast_marketing_influenced_sqo,
        sum(num_sales_qualified_for_total) as num_sales_qualified_for_total,
        sum(num_marketing_direct_sqo_for_total) as num_marketing_direct_sqo_for_total,
        sum(num_marketing_influenced_sqo_for_total) as num_marketing_influenced_sqo_for_total,
        sum(num_closed_won_for_total) as num_closed_won_for_total,
        sum(num_marketing_direct_closed_won_for_total) as num_marketing_direct_closed_won_for_total,
        sum(num_marketing_influenced_closed_won_for_total) as num_marketing_influenced_closed_won_for_total
    from with_metrics
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['report_date',
                                    'marketing_program',
                                    'marketing_team',
                                    'utm_campaign',
                                    'utm_content',
                                    'iso_country_code_2',
                                    'primary_product_code',
                                    'sub_region',
                                    'segment',
                                    ]
                                    ) }} as date_campaign_country_product_id,
        {{ dbt_utils.generate_surrogate_key(['report_date',
                                    'marketing_program',
                                    'marketing_team',
                                    'utm_campaign',
                                    'utm_content',
                                    'iso_country_code_2',
                                    'sub_region',
                                    'segment'
                                    ]
                                      ) }} as date_campaign_country_id,
        *
    from aggregated
)

select * from final

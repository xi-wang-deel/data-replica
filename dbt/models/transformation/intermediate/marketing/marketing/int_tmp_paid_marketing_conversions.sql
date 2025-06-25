-- int_tmp_paid_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['bi_daily']
) }}

{% set opportunity_types = ['new_logo', 'expansion', 'cross_sell', 'returning_logo', 'no_products'] %}

-- Import CTEs
with date_base as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

manual_inputs as (
    select distinct platform_source
    from {{ ref('stg_paid_platforms__paid_platforms_manual_inputs') }}
),

opportunity_attribution as (
    select
        a.*,
        a.utm_source in (select m.* from manual_inputs as m) as is_manual_input
    from {{ ref('int_tmp_attribution') }} as a
    where
        a.sales_qualified_date is not null
        and (a.marketing_team = 'paid' or a.marketing_program = 'regional')
),

-- pre-opportunity attribution
prospect_attribution as (
    select
        p.*,
        p.utm_source in (select m.* from manual_inputs as m) as is_manual_input
    from {{ ref('int_salesforce_prospects') }} as p
    where p.marketing_team = 'paid'
),

-- Aggregate opportunity metrics on the model's grain
opportunity_conversions as (
    select
        touched_at::date as reporting_date,
        funnel_stage,
        marketing_program,
        utm_source as traffic_source,
        coalesce(
            case
                when
                    utm_source not in ('linkedin', 'quora', 'twitter', 'peoplemanagingpeople', 'tiktok', 'mvf-global')
                    or not is_manual_input
                    then country_code
            end, 'no_country_attributed'
        ) as opportunity_country_code,
        utm_campaign as campaign_join_key,
        coalesce(
            case
                when
                    utm_source in ('facebook', 'linkedin', 'tiktok', 'quora', 'peoplemanagingpeople', 'mvf-global', 'capterra')
                    or is_manual_input
                    then utm_content
            end, 'no_ad_attributed'
        ) as ad_name,
        {{ dbt_utils.generate_surrogate_key(['touched_at::date', 'funnel_stage', 'marketing_program', 'utm_source',
            'opportunity_country_code', 'utm_campaign', 'ad_name']) }} as unique_key,
        count(distinct touchpoint_id) as touchpoints,
        -- ensure no double counting, each Opportunity totals to 1 when product dimension is excluded
        {% for opportunity_type in opportunity_types %}
            sum(case
                when opportunity_type_gtm = '{{ opportunity_type }}'
                    then opportunity_multiplier * product_opportunity_multiplier
            end) as opportunities_{{ opportunity_type }}_sales_qualified,
            sum(case
                when opportunity_type_gtm = '{{ opportunity_type }}'
                    then won * opportunity_multiplier * product_opportunity_multiplier
            end) as opportunities_{{ opportunity_type }}_won,
            -- no need to multiply by product_opportunity_multiplier, as monetary metrics can be aggregated
            sum(case
                when opportunity_type_gtm = '{{ opportunity_type }}'
                    then pipeline_mrr_generated * opportunity_multiplier
            end) as pipeline_mrr_{{ opportunity_type }},
            sum(case
                when opportunity_type_gtm = '{{ opportunity_type }}'
                    then estimated_arr_forecast * opportunity_multiplier
            end) as estimated_arr_forecast_{{ opportunity_type }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from opportunity_attribution
    group by all
),

-- Aggregate lead metrics on the model's grain
prospect_conversions as (
    select
        prospect_created_at::date as reporting_date,
        funnel_stage,
        marketing_program,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(
            case
                when
                    utm_source not in ('linkedin', 'quora', 'twitter', 'peoplemanagingpeople', 'tiktok', 'mvf-global')
                    or not is_manual_input
                    then prospect_country_code
            end, 'no_country_attributed'
        ) as prospect_country_code_adjusted,
        coalesce(utm_campaign, 'no_campaign_attributed') as campaign_join_key,
        coalesce(
            case
                when
                    utm_source in ('facebook', 'linkedin', 'tiktok', 'quora', 'peoplemanagingpeople', 'mvf-global', 'capterra')
                    or is_manual_input
                    then utm_content
            end, 'no_ad_attributed'
        ) as ad_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'traffic_source',
            'prospect_country_code_adjusted', 'campaign_join_key', 'ad_name']) }} as unique_key,
        count(prospect_id) as prospects,
        count(iff(sales_ready_date is not null, prospect_id, null)) as prospects_sales_ready,
        count(iff(sales_working_at is not null, prospect_id, null)) as prospects_sales_working,
        count(iff(first_demo_occurred_date is not null, prospect_id, null)) as prospects_demo_occurred,
        count(iff(first_demo_occurred_date is not null and mql_reason = 'Website Direct Demo', prospect_id, null))
            as prospects_demo_occurred_marketing_direct,
        count(iff(first_demo_occurred_date is not null and mql_reason != 'Website Direct Demo', prospect_id, null))
            as prospects_demo_occurred_marketing_influenced,
        prospects as touchpoints -- last click approach; 1 prospect = 1 touch
    from prospect_attribution
    group by all
),

-- Unify date ranges for each source
ranges_unioned as (
    select
        funnel_stage,
        marketing_program,
        traffic_source,
        opportunity_country_code as country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunity_conversions
    group by all
    union all
    select
        funnel_stage,
        marketing_program,
        traffic_source,
        prospect_country_code_adjusted as country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospect_conversions
    group by all
),

-- Extract start/end date for each combination
ranges as (
    select
        funnel_stage,
        marketing_program,
        traffic_source,
        country_code,
        campaign_join_key,
        ad_name,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.traffic_source',
            'r.country_code', 'r.campaign_join_key', 'r.ad_name']) }} as unique_key,
        d.date as reporting_date,
        r.funnel_stage,
        r.marketing_program,
        r.traffic_source,
        r.country_code,
        r.campaign_join_key,
        r.ad_name
    from
        date_base as d
        inner join ranges as r
            on d.date::date between r.start_date::date and r.end_date::date
),

final as (
    select
        ds.unique_key,
        ds.reporting_date,
        ds.funnel_stage,
        ds.marketing_program,
        ds.traffic_source,
        ds.country_code,
        ds.campaign_join_key,
        ds.ad_name,
        coalesce(pm.touchpoints, oca.touchpoints) as touchpoints,
        pm.prospects,
        pm.prospects_sales_ready,
        pm.prospects_sales_working,
        pm.prospects_demo_occurred,
        pm.prospects_demo_occurred_marketing_direct,
        pm.prospects_demo_occurred_marketing_influenced,
        {% for opportunity_type in opportunity_types %}
            oca.opportunities_{{ opportunity_type }}_sales_qualified,
            oca.opportunities_{{ opportunity_type }}_won,
            oca.pipeline_mrr_{{ opportunity_type }},
            oca.estimated_arr_forecast_{{ opportunity_type }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from
        date_spine as ds
        left join opportunity_conversions as oca
            on ds.unique_key = oca.unique_key
        left join prospect_conversions as pm
            on ds.unique_key = pm.unique_key
)

select * from final

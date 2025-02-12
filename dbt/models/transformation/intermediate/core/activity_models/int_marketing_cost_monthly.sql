--int_marketing_cost_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with paid_platforms as (
    select * from {{ ref('int_paid_platforms') }}
    -- LinkedIn provides free spend quotas (where costs are reported by the API but not actually billed). These are excluded to ensure accurate cost-to-budget comparisons.
    where is_free_spend = false
),

paid_search_keywords as (
    select * from {{ ref('int_tmp_paid_search_keywords') }}
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

non_search_costs as (
    select
        date_trunc('month', pp.traffic_date) as reporting_month,
        coalesce(c.deel_region, mc.deel_region, 'no_region_attributed') as region,
        coalesce(c.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(mc.segment, 'no_segment_attributed') as segment,
        coalesce(mc.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(mc.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sum(pp.cost) as paid_marketing_cost,
        sum(case when mc.campaign_group = 'acq' then pp.cost end) as paid_marketing_acquisition_cost,
        sum(case when mc.campaign_group = 'aware' then pp.cost end) as paid_marketing_awareness_cost,
        sum(case when mc.campaign_group in ('engage', 'consider') then pp.cost end) as paid_marketing_consideration_cost
    from
        paid_platforms as pp
        left join marketing_campaigns as mc
            on
                pp.marketing_program = mc.marketing_program
                and pp.platform_source = mc.utm_source
                and pp.campaign_join_key::varchar = mc.campaign_join_key
        left join
            countries as c
            on pp.iso_country_code_2 = c.alpha_2
    where
        pp.marketing_program not in ('paid_search', 'paid_brand_search')
    group by all
),

paid_search_costs as (
    select
        date_trunc('month', psk.traffic_date) as reporting_month,
        coalesce(mc.deel_region, 'no_region_attributed') as region,
        'no_sub_region_attributed' as sub_region,
        coalesce(mc.segment, 'no_segment_attributed') as segment,
        coalesce(mc.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(mc.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sum(psk.cost) as paid_marketing_cost,
        sum(case when mc.campaign_group = 'acq' then psk.cost end) as paid_marketing_acquisition_cost,
        sum(case when mc.campaign_group = 'aware' then psk.cost end) as paid_marketing_awareness_cost,
        sum(case when mc.campaign_group in ('engage', 'consider') then psk.cost end) as paid_marketing_consideration_cost
    from
        paid_search_keywords as psk
        left join marketing_campaigns as mc
            on
                psk.traffic_source = mc.utm_source
                and psk.campaign_id::varchar = mc.campaign_join_key
                and mc.marketing_program in ('paid_search', 'paid_brand_search')
    group by all
),

unioned as (
    select * from non_search_costs
    union all
    select * from paid_search_costs
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment', 'business_unit',
            'primary_product_code']) }} as unique_key,
        reporting_month,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        sum(paid_marketing_cost) as paid_marketing_cost,
        sum(paid_marketing_acquisition_cost) as paid_marketing_acquisition_cost,
        sum(paid_marketing_awareness_cost) as paid_marketing_awareness_cost,
        sum(paid_marketing_consideration_cost) as paid_marketing_consideration_cost
    from unioned
    group by all
)

select * from final

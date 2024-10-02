-- int_organization_revenue_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

revenues as ( -- get all revenues records
    select *
    from {{ ref('int_organization_revenue_daily') }}
),

revenue_org_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per org - used in date spine
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(reporting_date)::date as start_date,
        max(reporting_date)::date as end_date
    from revenues
    group by all
),

revenue_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(start_date)::date as start_date,
        max(end_date)::date as end_date
    from revenue_org_ranges_unioned
    group by all
),

enhanced_revenue_org_ranges as (
    select
        organization_id,
        business_unit,
        primary_product_code,
        date_trunc(month, start_date)::date as start_date,
        date_trunc(month, end_date)::date as end_date
    from revenue_org_ranges
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        ror.organization_id,
        ror.business_unit,
        ror.primary_product_code
    from
        date_base as d
        inner join enhanced_revenue_org_ranges as ror
            on d.date::date between ror.start_date::date and ror.end_date::date
),

revenue_metrics_monthly as ( -- group by month and list key revenue KPIs at organization level
    select
        date_trunc(month, r.reporting_date) as date,
        r.organization_id,
        r.business_unit,
        r.primary_product_code,
        sum(r.saas_revenue_usd) as saas_revenue_usd,
        sum(r.saas_revenue_deel_governed_usd) as saas_revenue_deel_governed_usd,
        sum(r.service_revenue_usd) as service_revenue_usd,
        sum(r.revenue_usd) as revenue_usd,
        sum(r.arr_usd) as arr_usd
    from revenues as r
    group by all
),

revenue_contributions_monthly as ( -- group by month and count distinct contracts contributing revenue
    select
        date_trunc(month, reporting_date) as date,
        business_unit,
        organization_id,
        primary_product_code,
        count(distinct contract_id) as contracts_generating_revenue
    from {{ ref('int_contract_revenue_daily') }}
    where revenue_usd > 0
    group by 1, 2, 3, 4
),

final as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit', 'rods.primary_product_code']) }}
            as unique_key,
        rods.date as reporting_month,
        rods.organization_id,
        rods.business_unit,
        rods.primary_product_code,

        rcm.contracts_generating_revenue,
        round(rmd.saas_revenue_usd, 2) as saas_revenue_usd,
        round(rmd.saas_revenue_deel_governed_usd, 2) as saas_revenue_deel_governed_usd,
        round(rmd.service_revenue_usd, 2) as service_revenue_usd,
        round(rmd.revenue_usd, 2) as revenue_usd,
        round(rmd.arr_usd, 2) as arr_usd,
        rmd.saas_revenue_usd > 0 or rmd.service_revenue_usd > 0 as is_organization_generating_saas_service_revenue_monthly
    from
        revenue_org_date_spine as rods
        left join revenue_metrics_monthly as rmd
            on
                rods.business_unit = rmd.business_unit
                and rods.date = rmd.date
                and rods.organization_id = rmd.organization_id
                and rods.primary_product_code = rmd.primary_product_code
        left join revenue_contributions_monthly as rcm
            on
                rods.business_unit = rcm.business_unit
                and rods.date = rcm.date
                and rods.organization_id = rcm.organization_id
                and rods.primary_product_code = rcm.primary_product_code
)

select *
from final

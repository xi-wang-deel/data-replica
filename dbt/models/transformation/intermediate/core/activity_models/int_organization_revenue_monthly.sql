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
    from {{ ref('dim_date') }}
    where date between '2018-11-14' and current_date()
),

revenues as ( -- get all revenues records
    select *
    from {{ ref('int_organization_revenue_daily') }}
),

revenue_retention as ( -- get all revenue retention records at monthly level
    select *
    from {{ ref('int_organization_retention_monthly') }}
),

distinct_bu as ( -- todo: move business unit mapping upstream
    select distinct business_unit
    from revenues
),

revenue_org_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per org - used in date spine
    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from revenues
    group by 1

    union all

    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from revenue_retention
    group by 1
),

revenue_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        min(start_date)::date as start_date,
        max(end_date)::date as end_date
    from revenue_org_ranges_unioned
    group by 1
),

enhanced_revenue_org_ranges as (
    select
        organization_id,
        date_trunc(month, start_date)::date as start_date,
        date_trunc(month, end_date)::date as end_date
    from revenue_org_ranges
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        ror.organization_id,
        burm.business_unit
    from
        date_base as d
        left join enhanced_revenue_org_ranges as ror
            on d.date::date between ror.start_date::date and ror.end_date::date
            -- use start and end date so that we have a record for each day in between
        left join distinct_bu as burm -- todo: move business unit mapping upstream
            -- no join key
),

revenue_metrics_monthly as ( -- group by month and list key revenue KPIs at organization level
    select
        date_trunc(month, r.date) as date,
        r.organization_id,
        r.business_unit,
        sum(r.revenue_usd) as revenue_usd,
        sum(r.mrr_usd) as mrr_usd,
        sum(r.arr_usd) as arr_usd
    from revenues as r
    group by 1, 2, 3
),

revenue_contributions_monthly as ( -- group by month and count distinct contracts contributing revenue
    select
        date_trunc(month, date) as date,
        business_unit,
        organization_id,
        count(distinct contract_id) as contracts_revenue_contributing
    from {{ ref('int_contract_revenue_daily') }}
    where revenue_usd > 0
    group by 1, 2, 3
),

final as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit']) }} as unique_key,
        rods.date,
        rods.organization_id,
        rods.business_unit,

        rcm.contracts_revenue_contributing,
        round(rmd.revenue_usd, 2) as revenue_usd,
        round(rmd.mrr_usd, 2) as mrr_usd,
        round(rmd.arr_usd, 2) as arr_usd,

        -- CLV 12m
        rr.mrr_trailing_12m,
        -- NRR 1m, 3m, 12m
        rr.mrr_prev_1m,
        rr.mrr_qual_1m,
        rr.mrr_prev_3m,
        rr.mrr_qual_3m,
        rr.mrr_prev_12m,
        rr.mrr_qual_12m,
        -- organization retention & churn
        rr.is_organization_qual_1m,
        rr.is_organization_retained_1m,
        rr.is_organization_churn_1m,
        rr.is_organization_new_1m,
        rr.is_organization_qual_3m,
        rr.is_organization_retained_3m,
        rr.is_organization_churn_3m,
        rr.is_organization_new_3m,
        rr.is_organization_qual_12m,
        rr.is_organization_retained_12m,
        rr.is_organization_churn_12m,
        rr.is_organization_new_12m,

        rr.is_organization_new_or_returning_1m,
        rr.is_organization_new_or_returning_3m,
        rr.is_organization_new_or_returning_12m

    from
        revenue_org_date_spine as rods
        left join revenue_metrics_monthly as rmd
            on
                rods.business_unit = rmd.business_unit
                and rods.date = rmd.date
                and rods.organization_id = rmd.organization_id
        left join revenue_contributions_monthly as rcm
            on
                rods.business_unit = rcm.business_unit
                and rods.date = rcm.date
                and rods.organization_id = rcm.organization_id
        left join revenue_retention as rr
            on
                rods.business_unit = rr.business_unit
                and rods.date = rr.date
                and rods.organization_id = rr.organization_id
)

select *
from final

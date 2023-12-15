-- int_organization_revenue_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date between '2018-11-14' and current_date()
),

revenues as ( -- get all revenues records
    select *
    from {{ ref('int_organization_revenue_daily') }}
),

distinct_bu as (
    select distinct business_unit
    from revenues
),

revenue_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from revenues
    group by 1
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        ror.organization_id,
        burm.business_unit
    from
        date_base as d
        left join revenue_org_ranges as ror
            on d.date::date between date_trunc(month, ror.start_date::date) and date_trunc(month, ror.end_date::date)
            -- use start and end date so that we have a record for each day in between
        left join distinct_bu as burm -- todo: need to define a MASTER mapping file so we have all options on org spine
-- no join key
),

revenue_metrics_monthly as ( -- group by day and list key revenue KPIs at organization level
    select
        date_trunc(month, r.date) as date,
        r.organization_id, --noqa
        r.business_unit,
        -- core metrics
        round(sum(r.revenue_usd), 2) as revenue_usd,
        round(sum(r.mrr_usd), 2) as mrr_usd,
        round(sum(r.arr_usd), 2) as arr_usd
    from revenues as r
    group by 1, 2, 3
),

revenue_contributions_monthly as (
    select
        date_trunc(month, date) as date,
        business_unit,
        organization_id,
        count(distinct contract_id) as revenue_contributing_contracts
    from {{ ref('int_contract_revenue_daily') }}
    where revenue_usd > 0
    group by 1, 2, 3
),

final as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit']) }} as unique_key,
        rods.date,
        rods.organization_id,
--         rmd.product_type,
        rods.business_unit,
        rcm.revenue_contributing_contracts,
        rmd.revenue_usd,
        rmd.mrr_usd,
        rmd.arr_usd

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
)

select *
from final

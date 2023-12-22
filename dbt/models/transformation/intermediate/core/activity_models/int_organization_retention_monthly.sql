-- int_organization_retention_monthly.sql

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

distinct_bu as ( -- todo: move business unit mapping upstream
    select distinct business_unit
    from revenues
),

revenue_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date,
        max(revenue_usd) as max_monthly_revenue
    from revenues
    group by 1
    having max_monthly_revenue > 500
),

enhanced_revenue_org_ranges as (
    select
        organization_id,
        date_trunc(month, start_date)::date as start_month,
        case
            when date_trunc(month, end_date)::date + interval '12 months' > date_trunc(month, current_date)::date -- remove future dates
                then date_trunc(month, current_date)::date
            else date_trunc(month, end_date)::date + interval '12 months'
        end as end_month,
        max_monthly_revenue
    from revenue_org_ranges
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        ror.organization_id,
        ror.start_month,
        ror.end_month,
        datediff(month, ror.start_month, ror.end_month) as lifespan_months,
        datediff(month, ror.start_month, d.date) as months_since_start_month,
        ror.max_monthly_revenue,
        burm.business_unit
    from
        date_base as d
        left join enhanced_revenue_org_ranges as ror
            on d.date::date between ror.start_month::date and ror.end_month::date
            -- use start and end date so that we have a record for each day in between
        left join distinct_bu as burm -- todo: move business unit mapping upstream
-- no join key
),

revenue_metrics_monthly as ( -- group by month and list key revenue KPIs at organization level
    select
        date_trunc(month, r.date)::date as date,
        r.organization_id,
        r.business_unit,
        sum(r.revenue_usd) as revenue_usd,
        sum(r.mrr_usd) as mrr_usd,
        sum(r.arr_usd) as arr_usd
    from revenues as r
    group by 1, 2, 3
),

retention_base as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit']) }} as unique_key,
        rods.date,
        rods.organization_id,
        rods.start_month,
        rods.end_month,
        rods.lifespan_months,
        rods.months_since_start_month,
        rods.max_monthly_revenue,
        rods.business_unit,
        -- CLV 12m
        sum(rmd.mrr_usd) over (partition by rods.organization_id, rods.business_unit order by rods.date rows between 11 preceding and current row) as mrr_trailing_12m_base, -- helper calculation
        iff(rods.months_since_start_month = 11, mrr_trailing_12m_base, null) as mrr_trailing_12m,
        -- NRR 1m, 3m, 12m
        rmd.mrr_usd,

        sum(rmd.mrr_usd)
            over (partition by rods.organization_id, rods.business_unit order by rods.date rows between 1 preceding and 1 preceding)
            as mrr_prev_1m,
        iff(mrr_prev_1m is not null, rmd.mrr_usd, null) as mrr_qual_1m,
        sum(rmd.mrr_usd)
            over (partition by rods.organization_id, rods.business_unit order by rods.date rows between 3 preceding and 3 preceding)
            as mrr_prev_3m,
        iff(mrr_prev_3m is not null, rmd.mrr_usd, null) as mrr_qual_3m,
        sum(rmd.mrr_usd)
            over (partition by rods.organization_id, rods.business_unit order by rods.date rows between 12 preceding and 12 preceding)
            as mrr_prev_12m,
        iff(mrr_prev_12m is not null, rmd.mrr_usd, null) as mrr_qual_12m,

        -- organization retention & churn
        iff(mrr_prev_1m is not null, true, false) as is_organization_qual_1m,
        iff(mrr_prev_3m is not null, true, false) as is_organization_qual_3m,
        iff(mrr_prev_12m is not null, true, false) as is_organization_qual_12m,

        iff(mrr_prev_1m is not null and rmd.mrr_usd is not null, true, false) as is_organization_retained_1m,
        iff(mrr_prev_3m is not null and rmd.mrr_usd is not null, true, false) as is_organization_retained_3m,
        iff(mrr_prev_12m is not null and rmd.mrr_usd is not null, true, false) as is_organization_retained_12m,

        iff(mrr_prev_1m is not null and rmd.mrr_usd is null, true, false) as is_organization_churn_1m,
        iff(mrr_prev_3m is not null and rmd.mrr_usd is null, true, false) as is_organization_churn_3m,
        iff(mrr_prev_12m is not null and rmd.mrr_usd is null, true, false) as is_organization_churn_12m,

        iff(mrr_prev_1m is null and rmd.mrr_usd is not null, true, false) as is_organization_new_1m,
        iff(mrr_prev_3m is null and rmd.mrr_usd is not null, true, false) as is_organization_new_3m,
        iff(mrr_prev_12m is null and rmd.mrr_usd is not null, true, false) as is_organization_new_12m

    from
        revenue_org_date_spine as rods
        left join revenue_metrics_monthly as rmd
            on
                rods.business_unit = rmd.business_unit
                and rods.date = rmd.date
                and rods.organization_id = rmd.organization_id
),

final as (
    select
        *,

        sum(mrr_prev_1m)
            over (partition by organization_id, date order by date)
            as org_mrr_prev_1m,
        sum(mrr_prev_3m)
            over (partition by organization_id, date order by date)
            as org_mrr_prev_3m,
        sum(mrr_prev_12m)
            over (partition by organization_id, date order by date)
            as org_mrr_prev_12m,

        iff(org_mrr_prev_1m is null, true, false) as is_organization_new_or_returning_1m,
        iff(org_mrr_prev_3m is null, true, false) as is_organization_new_or_returning_3m,
        iff(org_mrr_prev_12m is null, true, false) as is_organization_new_or_returning_12m

    from retention_base
)

select *
from final

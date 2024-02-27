-- int_organization_spine_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

-- todo: this should be on a monthly schedule

with date_base as ( -- import date values (month only) for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date between '2018-11-14' and current_date()
),

distinct_bu as ( -- import business units
    select distinct business_unit
    from {{ ref('business_unit_revenue_mapping') }}
),

first_revenue_month_per_org as ( -- todo: move to dim_org
    select
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id,
        min(revenue_date) as min_revenue_date
    from {{ ref('fact_revenues_base') }}
    group by 1
),

organization_daily_stats as ( -- import for data points on organization level
    select *
    from {{ ref('fact_organization_daily') }}
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from organization_daily_stats
    group by 1
),

enhanced_active_org_ranges as (
    select
        aor.organization_id,
        date_trunc(month, aor.start_date)::date as start_date,
        date_trunc(month, aor.end_date)::date as end_date,
        frmpo.min_revenue_date
    from
        active_org_ranges as aor
        left join first_revenue_month_per_org as frmpo
            on aor.organization_id = frmpo.organization_id
),

final as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id', 'burm.business_unit']) }} as unique_key,
        d.date,
        cor.organization_id,
        burm.business_unit,
        case  -- todo: move to dim_org
            when date_trunc(month, d.date) between cor.min_revenue_date and cor.min_revenue_date + interval '2 months' then 'new'
            when date_trunc(month, d.date) > cor.min_revenue_date + interval '2 months' then 'existing'
            else 'pre_new'
        end as organization_custom_new_status
    from
        date_base as d
        left join enhanced_active_org_ranges as cor
            on d.date::date between cor.start_date::date and cor.end_date::date
            -- use start and end date so that we have a record for each day in between
        left join distinct_bu as burm
-- no join key
)

select *
from final

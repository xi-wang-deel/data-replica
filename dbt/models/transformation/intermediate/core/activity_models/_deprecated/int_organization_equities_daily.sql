-- int_organization_equities_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core'],
    enabled = false,
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

equity_by_org_by_day as ( -- define KPIs for equities created
    select
        created_at::date as date,
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id,
        'connectivity' as business_unit,
        count(*) as equities_created
    from {{ ref('int_equities') }}
    group by 1, 2, 3
),

final as ( -- combine equity KPI and date spine
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'eod.organization_id', 'eod.business_unit']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        eod.organization_id,
        eod.business_unit,
        eod.equities_created
    from
        date_base as d
        left join equity_by_org_by_day as eod
            on d.date = eod.date
            -- joining on created date so we have a record per day where organization has an equity created
)

select *
from final

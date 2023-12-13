-- int_organization_deelhr_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

hr_usage as ( -- import HR records
    select
        {{ dbt_utils.generate_surrogate_key(['snapshot_date' , 'organization_id']) }} as unique_key,
        *
    from {{ ref('stg_deel_hr__usage') }}
),

hr_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        min(snapshot_date)::date as start_date,
        max(snapshot_date)::date as end_date
    from hr_usage
    group by 1
),

hr_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'hor.organization_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        hor.organization_id
    from
        date_base as d
        left join hr_org_ranges as hor
            on d.date between hor.start_date and hor.end_date
            -- join between start and end so we have a record per day active
),

final as ( -- combine HR data with date spine for record between start and end of usage
    select distinct
        hods.unique_key,
        hods.date,
        hods.is_month_last_day_or_now,
        hods.organization_id,
        ipa.is_deel_hr_enabled,
        ipa.deel_hr_last_enabled_at,
        hr_usage.onboarding_count as employee_onboarding_count,
        hr_usage.active_count as employee_active_count,
        hr_usage.offboarding_count as employee_offboarding_count
    from hr_org_date_spine as hods
        left join hr_usage
            on hods.unique_key = hr_usage.unique_key
        left join {{ ref('int_product_activations') }} as ipa
            on hods.organization_id = ipa.organization_id
)

select *
from final

-- time_off_activity.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'time_off_activity_id',
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with date_base as (
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where
        date <= current_date
        and date >= '2023-01-01' -- deel hr release date
),

orgs_with_integrations as ( -- in order to exclude all orgs who have had a time off sync in the last 3 months
    select distinct organization_id
    from {{ ref('fact_integration_syncs') }}
    where
        sync_item in ('gp_time_off', 'time_off')
        and sync_created_at >= dateadd(month, -3, current_date)
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['db.date', 'time_offs.organization_id', 'time_offs.contract_type']) }}
            as time_off_activity_id,
        db.date,
        time_offs.contract_type,
        time_offs.organization_id,
        org.company_size_segment,
        datediff(month, org.first_payment_date, current_date) as time_since_onboarding,
        dhru.active_count as count_active_workers_on_date,
        coalesce(count(distinct time_offs.requestor_profile_id), 0) as count_requestors_last_3_months,
        case
            when count_active_workers_on_date != 0
                then
                    cast(count_requestors_last_3_months / count_active_workers_on_date as decimal(10, 2))
        end as ratio

    from date_base as db
        left join {{ ref('time_off_requests') }} as time_offs -- creating a 3 month moving window
            on
                db.date >= time_offs.created_at
                and time_offs.created_at >= dateadd(month, -3, db.date)
        left join {{ ref('base_organization') }} as org
            on time_offs.organization_id = org.organization_id
        left join {{ ref('stg_deel_hr__usage') }} as dhru
            on
                db.date = dhru.snapshot_date
                and time_offs.organization_id = dhru.organization_id
    where
        time_offs.contract_type in ('employee', 'global_payroll')
        and time_offs.organization_id not in (select organization_id from orgs_with_integrations)
    group by
        time_off_activity_id,
        db.date,
        time_offs.contract_type,
        time_offs.organization_id,
        org.company_size_segment,
        time_since_onboarding,
        dhru.active_count
)

select *
from final

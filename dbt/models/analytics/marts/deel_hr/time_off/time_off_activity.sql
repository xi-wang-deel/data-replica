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

deel_hr_orgs as (
    select distinct fom.organization_id
    from {{ ref('int_organization_deelhr_daily') }} as fom
        left join {{ ref('dim_organization') }} as org
            on fom.organization_id = org.organization_id
    where
        org.count_total_contracts_active >= 1
        and fom.reporting_date >= '2023-01-01'
        and not org.is_churn
),

contract_types as (
    select distinct contract_type
    from {{ ref('time_off_requests') }}
    where contract_type in ('employee', 'global_payroll')
),

cross_join as (
    select
        db.date,
        dhr.organization_id,
        ct.contract_type
    from date_base as db
        cross join deel_hr_orgs as dhr
        cross join contract_types as ct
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
        {{ dbt_utils.generate_surrogate_key(['db.date', 'db.organization_id', 'db.contract_type']) }}
            as time_off_activity_id,
        db.date,
        db.contract_type,
        db.organization_id,
        org.company_size_segment,
        datediff(month, org.first_payment_date, current_date) as time_since_onboarding,
        coalesce(dhru.active_count, 0) as count_active_workers_on_date,
        coalesce(count(distinct time_offs.requestor_profile_id), 0) as count_requestors_on_date,
        sum(count_requestors_on_date)
            over (partition by db.organization_id, db.contract_type order by db.date asc rows between 90 preceding and current row)
            as count_requestors_last_3_months,
        cast(div0(count_requestors_last_3_months, count_active_workers_on_date) as decimal(10, 2)) as ratio

    from cross_join as db
        left join {{ ref('time_off_requests') }} as time_offs -- creating a 3 month moving window
            on
                db.organization_id = time_offs.organization_id
                and date_trunc(day, time_offs.created_at) = db.date
                and db.contract_type = time_offs.contract_type
        left join {{ ref('base_organization') }} as org
            on time_offs.organization_id = org.organization_id
        left join {{ ref('stg_deel_hr__usage') }} as dhru
            on
                db.date = dhru.snapshot_date
                and db.organization_id = dhru.organization_id
    where
        db.organization_id not in (select organization_id from orgs_with_integrations)
    group by
        time_off_activity_id,
        db.date,
        db.contract_type,
        db.organization_id,
        org.company_size_segment,
        time_since_onboarding,
        dhru.active_count
)

select *
from final

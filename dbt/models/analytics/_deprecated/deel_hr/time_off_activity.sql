-- time_off_activity.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'time_off_activity_id',
    schema = 'deel_hr',
    tags = ['hourly'],
    enabled = false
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

cross_join as (
    select
        db.date,
        dhr.organization_id,
        ct.value::varchar as contract_type
    from date_base as db
        cross join deel_hr_orgs as dhr
        cross join lateral flatten(input => array_construct('eor', 'gp')) as ct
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
        {{ dbt_utils.generate_surrogate_key(['db.date', 'db.organization_id', 'db.contract_type', 'contracts.worker_country']) }}
            as time_off_activity_id,
        db.date,
        db.contract_type,
        db.organization_id,
        org.company_size_segment,
        contracts.worker_country,
        datediff(month, org.first_payment_date, current_date) as time_since_onboarding,
        coalesce(dhru.active_count, 0) as count_active_workers_on_date,
        coalesce(count(distinct time_offs.requestor_profile_id), 0) as count_requestors_on_date,
        sum(count_requestors_on_date)
            over (
                partition by db.organization_id, db.contract_type, contracts.worker_country
                order by db.date asc rows between 90 preceding and current row
            )
            as count_requestors_last_3_months,
        cast(div0(count_requestors_last_3_months, count_active_workers_on_date) as decimal(10, 2)) as ratio

    from cross_join as db
        left join {{ ref('time_off_requests') }} as time_offs -- creating a 3 month moving window
            on
                db.organization_id = time_offs.organization_id
                and time_offs.created_at::date = db.date
                and db.contract_type
                = iff(
                    time_offs.contract_type = 'global_payroll', 'gp',
                    iff(time_offs.contract_type = 'employee', 'eor', time_offs.contract_type)
                )
        left join {{ ref('base_organization') }} as org
            on time_offs.organization_id = org.organization_id
        left join {{ ref('stg_deel_hr__usage') }} as dhru
            on
                db.date = dhru.snapshot_date
                and db.organization_id = dhru.organization_id
        left join {{ ref('int_contract_activity_daily') }} as contracts
            on
                db.organization_id = contracts.organization_id
                and db.contract_type = contracts.contract_type_main
                and contracts.activated_at::date = db.date
    where
        db.organization_id not in (select organization_id from orgs_with_integrations)
    group by all
)

select *
from final

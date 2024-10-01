-- fact_employee_contracts_monthly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with terminations as (
    select ict.*
    from {{ ref('int_contract_terminations') }} as ict
        left join {{ ref('int_contracts') }} as ic
            on ict.contract_id = ic.contract_id
    where ic.organization_id = 3536
),

deel_employees as (
    select distinct
        contract_oid,
        hris_profile_id
    from {{ ref('dim_deel_employees_hris') }}
),

contracts_monthly as (
    select
        date_trunc(month, iac.date) as month,
        iac.contract_oid,
        iac.contract_id,
        de.hris_profile_id,
        iac.client_profile_id,
        iac.client_legal_entity_id,
        iac.worker_profile_id as contractor_profile_id,
        iac.organization_id,
        iac.contract_type_main,
        iac.contract_type_group,
        iac.job_title,
        iac.compensation_rate,
        iac.annualized_compensation_estimated,
        iac.compensation_rate_usd,
        iac.annualized_compensation_estimated_usd,
        iac.is_active_on_date as is_active,
        iac.first_work_date as start_date,
        iac.activated_at as activated_at,
        iac.deactivated_at as deactivated_at,
        t.termination_end_date as termination_end_date,
        {{ is_last_day_or_now('month') }}
    from {{ ref('int_contract_activity_daily') }} as iac
        inner join deel_employees as de
            on iac.contract_oid = de.contract_oid
        left join terminations as t
            on iac.contract_id = t.contract_id
    where
        iac.organization_id = 3536
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'month']) }} as unique_key,
        *,
        lead(job_title) over (partition by contract_oid order by month desc) as last_month_job_title,
        (date_trunc(month, start_date) = month) as was_hired_this_month,
        coalesce(
            activated_at <= month and coalesce(least(deactivated_at, termination_end_date) > month, true),
            false
        ) as is_active_first_day_of_month,
        coalesce(
            activated_at <= date_trunc(quarter, month)
            and coalesce(least(deactivated_at, termination_end_date) > date_trunc(quarter, month), true), false
        ) as is_active_first_day_of_quarter,
        coalesce(
            activated_at <= date_trunc(year, month)
            and coalesce(least(deactivated_at, termination_end_date) > date_trunc(year, month), true), false
        ) as is_active_first_day_of_year,
        coalesce(termination_end_date is not null and date_trunc(month, termination_end_date) = month, false) as was_terminated_this_month,
        coalesce(lead(job_title) over (partition by contract_oid order by month desc) != job_title, false) as was_job_title_changed,
        case
            when last_day(month) > current_date then false
            when
                activated_at <= last_day(month)
                and coalesce(deactivated_at >= last_day(month), true)
                then true
            else false
        end as was_active_on_last_day_of_month,
        case
            when last_day(month, quarter) > current_date then false
            when
                activated_at <= last_day(month, quarter)
                and coalesce(deactivated_at >= last_day(month, quarter), true)
                then true
            else false
        end as was_active_on_last_day_of_quarter,
        (lower(job_title) like any ('%president%', '%director%', '%head%')) as is_key_hire
    from contracts_monthly
    where is_month_last_day_or_now = true
)

select *
from final

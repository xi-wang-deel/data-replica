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
        iac.contractor_profile_id,
        iac.organization_id,
        iac.contract_type_main,
        iac.contract_type_group,
        iac.job_title,
        iac.compensation_rate,
        iac.annualized_compensation_estimated,
        iac.compensation_rate_usd,
        iac.annualized_compensation_estimated_usd,
        iac.is_active,
        iac.activated_at as activated_at,
        iac.deactivated_at as deactivated_at,
        t.termination_end_date as termination_end_date
    from {{ ref('int_all_contracts_activity') }} as iac
        inner join deel_employees as de
            on iac.contract_oid = de.contract_oid
        left join terminations as t
            on iac.contract_id = t.contract_id
    where iac.is_month_last_day_or_now = true
),

final as (
    select
        *,
        lead(job_title) over (partition by contract_oid order by month desc) as last_month_job_title,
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
        end as was_active_on_last_day_of_quarter
    from contracts_monthly
)

select *
from final

-- dim_workers_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd'],
    )
}}

with hris_employees as (
    select *
    from {{ ref('ddd_int_workers') }}
),

last_hris_compensation as ( -- Get the Main HRIS compensation record for each Deel HRIS Employment
    select
        hc.hris_compensation_id,
        hc.hris_employment_id,
        hc.rate,
        hc.scale,
        hc.currency,
        hc.compensation_type,
        hc.created_at
    from {{ ref('stg_deel_public__hris_compensations') }} as hc
    where hc.compensation_type = 'MAIN'
),

hris_terminations as (
    select
        contract_id,
        termination_end_date
    from {{ ref('ddd_int_terminations') }}
),

direct_report_count as ( -- Counts the number of direct reports per Manager
    select
        he.manager_hris_profile_id,
        count(distinct he.hris_profile_id) as count_direct_reports
    from hris_employees as he
        left join hris_terminations as ht
            on he.contract_id = ht.contract_id
    where
        he.manager_worker_id is not null
        and he.start_date < current_date
        and (
            coalesce(ht.termination_end_date, he.contract_completed_at) is null
            or coalesce(ht.termination_end_date, he.contract_completed_at) > current_date
        )
        and he.is_primary = true
    group by all
),

final as (
    select
        -- IDs
        he.hris_profile_id,
        he.worker_id,
        he.hris_employment_id,
        he.client_legal_entity_id,
        he.organization_id,
        he.organization_uuid,
        he.team_id,
        he.contract_oid,
        he.contract_id,
        he.slack_user_id,

        -- Identity Fields
        he.preferred_first_name,
        he.preferred_last_name,
        he.full_name,
        he.legal_first_name,
        he.legal_last_name,
        he.work_email,
        he.date_of_birth,
        he.nationality,

        -- Contact Details
        he.phone_number,
        he.email as personal_email,

        -- Location Fields
        he.full_address,
        he.street,
        he.state_province,
        he.city,
        he.country as residence_country_code,
        he.contract_country as contract_country_code,

        -- Demographics
        he.ethnicity,
        he.gender,

        -- Contract
        he.contract_type_main,
        he.contract_created_at,
        he.start_date,
        he.contract_start_date,
        he.contract_completed_at,
        he.worker_status,
        he.contract_status,
        he.contract_url,
        he.contract_scope,

        -- Compensation
        lhc.currency as compensation_currency,
        lhc.scale as compensation_period,
        lhc.rate as compensation_rate,
        case
            when lhc.scale = 'annual' then lhc.rate
            when lhc.scale = 'monthly' then lhc.rate * 12
            when lhc.scale = 'semimonthly' then lhc.rate * 24
        end as base_annual_compensation,

        -- Org Chart
        he.manager_preferred_name,
        he.manager_first_name,
        he.manager_last_name,
        he.manager_work_email,
        he.manager_worker_id,
        drc.count_direct_reports,

        -- Work
        coalesce(
            he.start_date < current_date
            and (
                coalesce(ht.termination_end_date, he.contract_completed_at) is null
                or coalesce(ht.termination_end_date, he.contract_completed_at) >= current_date
            ), false
        ) as is_worker_active,
        he.seniority_level,
        he.job_title,
        coalesce(drc.count_direct_reports >= 1, false) as is_manager,
        case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end as tenure_days,
        floor((case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end) / 30) as tenure_months,
        floor((case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end) / 365) as tenure_years,

        -- Hire

        -- Payslips

        -- Termination
        -- Putting termination information in a dim_terminations table instead

        -- Work Location
        he.timezone

    from hris_employees as he
        left join last_hris_compensation as lhc
            on he.hris_employment_id = lhc.hris_employment_id
        left join hris_terminations as ht
            on he.contract_id = ht.contract_id
        left join direct_report_count as drc
            on he.hris_profile_id = drc.manager_hris_profile_id
)

select *
from final

-- dim_worker_employment_terms_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source'],
    )
}}

with final as (
    select
        et.unique_key,
        et.contract_oid as contract_id,
        et.hris_employment_id,
        et.deel_people_id,
        et.team_id,
        et.client_legal_entity_id,
        et.user_id,
        et.organization_uuid as organization_id,
        et.worker_id,
        et.contract_type,
        c.contract_category,
        et.worker_status,
        et.is_primary,
        et.contract_name,
        et.job_title,
        et.seniority_level,
        et.contract_scope,
        et.contract_country,
        et.contract_state,
        et.payroll_department,
        et.payroll_division,
        et.is_active_employment_term,
        et.is_hourly_compensation,
        et.compensation_currency,
        et.compensation_scale,
        et.compensation_rate,
        et.annualized_compensation_estimated,
        et.start_date,
        et.expected_end_date,
        et.actual_end_date,
        et.end_date,
        et.effective_from,
        et.effective_to
    from {{ ref('ddd_int_employment_terms') }} as et
        left join {{ ref('ddd_int_worker_contracts') }} as c
            on et.contract_oid = c.contract_oid
    where et.organization_uuid is not null
)

select *
from final

-- dim_worker_contracts_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd'],
    )
}}

with final as (
    select
        contract_id,
        contract_oid,
        hris_employment_id,
        hris_profile_id,
        user_id,
        worker_id,
        contract_name,
        job_title,
        seniority_level,
        contract_scope,
        contract_country,
        contract_state,
        team_id,
        organization_id,
        organization_uuid,
        client_legal_entity_id,
        contract_type_main,
        status,
        worker_status,
        pdf,
        description,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        annualized_compensation_estimated,
        is_primary_employment,
        is_hourly_compensation,
        is_contract_active,
        first_work_date,
        on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at
    from {{ ref('ddd_int_worker_contracts') }}
    where organization_id is not null

)

select *
from final

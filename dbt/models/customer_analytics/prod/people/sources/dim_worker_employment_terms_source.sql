-- dim_worker_employment_terms_source.sql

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
        unique_key,
        contract_id,
        contract_oid,
        hris_employment_id,
        hris_profile_id,
        team_id,
        client_legal_entity_id,
        user_id,
        organization_id,
        organization_uuid,
        worker_id,
        worker_status,
        is_primary,
        contract_name,
        job_title,
        seniority_level,
        contract_scope,
        contract_country,
        contract_state,
        is_active_employment_term,
        is_hourly_compensation,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        annualized_compensation_estimated,
        start_date,
        expected_end_date,
        actual_end_date,
        end_date,
        effective_from,
        effective_to
    from {{ ref('ddd_int_employment_terms') }}
    where organization_id is not null
)

select *
from final

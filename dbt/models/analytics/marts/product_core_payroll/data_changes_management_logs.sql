{{
  config(
    materialized = 'table',
    unique_key = 'change_log_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    tags = ['hourly']
  )
}}

select
    -- IDs
    change_log_id,
    legal_entity_id,
    pkey,
    employee_contract_oid,
    data_point_id,

    -- Strings
    legal_entity_name,
    employment_country_code,
    data_point_name,

    -- Numerics
    -- Booleans
    is_checked_by_prm,

    -- Dates
    -- Timestamps
    created_at,
    last_checked_at

    -- Semi-structured data

from {{ ref('int_change_log_data_points_joined') }}

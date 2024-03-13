-- dim_prm_cfm_countries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with prm_cfm as (
    select *
    from {{ ref('int_prm_cfm_countries') }}
    where is_current_data = true
),

final as (
    select
        -- IDs
        unique_key,
        deel_profile_id,

        -- Strings
        country_code,
        country_name,
        deel_work_email,
        manager_type,
        name,

        -- Numerics
        -- Booleans
        is_employee_active_now,

        -- Dates
        employee_start_date,
        employee_end_date,
        ingested_date

        -- Timestamps

    from prm_cfm
)

select *
from final

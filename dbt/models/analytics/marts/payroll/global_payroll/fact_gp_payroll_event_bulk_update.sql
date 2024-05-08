-- fact_gp_payroll_event_bulk_update.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'payroll_event_bulk_update_log_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payroll_event_bulk_update_log_id,
        payroll_event_id,
        uploaded_by,

        -- Strings
        file_name_uploaded,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

    from {{ ref('stg_deel_employment__payroll_event_bulk_update_log') }}
)

select *
from final

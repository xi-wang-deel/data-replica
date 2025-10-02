-- fact_deel_local_payroll_cycles.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_run_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        payroll_run_id,

        -- strings
        -- Numerics
        count(*) as count_inputs,
        count_if(source = 'SCREEN') as count_screen_inputs,
        count_if(source = 'API') as count_api_inputs,
        count_if(source = 'UPLOADS') as count_upload_inputs,
        round(datediff(hour, min(provider_timestamp), max(provider_timestamp)) / 24, 2) as delta_first_last_timestamp_days,

        -- Booleans
        count(*) = count_if(source = 'API') as is_cycle_automated,

        -- Dates
        -- Timestamps
        min(provider_timestamp) as first_input_timestamp,
        max(provider_timestamp) as last_input_timestamp

    from {{ ref('int_provider_change_log_mapped') }}
    where payroll_run_id is not null
    group by all
)

select *
from final

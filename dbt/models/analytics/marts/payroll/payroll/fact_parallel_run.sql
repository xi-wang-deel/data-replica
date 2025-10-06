-- fact_parallel_run.sql

{{ config(
    materialized = 'view',
    unique_key = 'comparison_run_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select

        -- IDs
        comparison_run_id,
        comparison_id,
        legal_entity_id,
        payroll_event_id,
        created_by_user_id,

        -- Strings  
        errors,

        -- Numerics
        threshold_value,

        -- Booleans
        is_comparison_run_finished,
        is_comparison_run_successful,

        -- Timestamps
        icp_g2n_uploaded_at,
        comparison_run_completed_at

    from {{ ref('int_g2n_parallel_run') }}
)

select *
from final

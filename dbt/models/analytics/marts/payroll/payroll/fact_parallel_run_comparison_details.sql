-- fact_parallel_run_comparison_details.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with final as (
    select

    -- IDs
        unique_key,
        comparison_run_id,
        comparison_rule_id,
        comparison_variance_id,

        -- Strings
        source_field,
        target_field,
        is_matcher,
        variance_status,

        -- Numerics
        source_value,
        target_value,
        difference_absolute,

        -- Booleans

        -- Timestamps
        variance_created_at

    from {{ ref('int_g2n_parallel_run_comparison_details') }}
)

select *
from final

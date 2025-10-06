-- fact_payroll_qa_runs.sql

{{ config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payroll_qa_run_id,
        payroll_event_id,
        public_id,

        -- Strings
        overruled_flags_count,
        solved_flags_count,
        last_report_flags_count,
        pending_flags_count,
        fixed_flags_count,
        qa_type,
        aggregator_alias,


        -- Numerics
        -- Booleans
        coalesce(overruled_flags_count = 0 and pending_flags_count = 0, false) as has_qa_pickedup_0_amount_total,
        coalesce(overruled_flags_count > 0 and pending_flags_count = 0, false) as has_qa_pickedup_0_amount_overruled,
        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_payroll_qa_runs') }}
)

select *
from final

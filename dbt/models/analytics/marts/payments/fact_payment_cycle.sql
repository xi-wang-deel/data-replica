-- fact_payment_cycle.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        payment_cycle_id,
        contract_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans
        is_reminder_sent,
        disable_withholding_tax,
        completed_by_amendment,

        -- Dates

        -- Timestamps
        start_at,
        end_at,
        due_at,
        issue_at,
        created_at

        -- Semi-structured data
    from
        {{ ref('stg_deel_public__payment_cycle') }}
)

select *
from final

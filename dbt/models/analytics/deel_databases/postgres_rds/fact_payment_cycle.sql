-- fact_payment_cycle.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        payment_cycle_id,
        contract_id,
        is_reminder_sent,
        status,
        disable_withholding_tax,
        completed_by_amendment,
        start_at,
        end_at,
        due_at,
        issue_at,
        created_at
    from
        {{ ref('stg_deel_public__payment_cycle') }}
)

select *
from final

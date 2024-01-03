-- automation_approval_results.sql

{{
  config(
    materialized = 'table',
    unique_key = 'automation_approval_result_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        automation_approval_result_id,
        rule_id,
        resource_id,
        previous_payment_id,

        -- Strings
        previous_payment_status,
        last_payment_attempt_status,
        rejection_reason,

        -- Numerics
        limit_in_usd,
        payment_amount_in_usd,

        -- Booleans
        is_success,
        is_previous_invoice_paid_or_first_time,
        has_at_least_one_child_invoice,
        has_eor_in_team,
        has_final_payments,
        has_only_one_team,
        is_first_attempt_or_last_attempt_succeeded,
        is_root_invoice,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_public__automation_approval_results') }}
)

select *
from final

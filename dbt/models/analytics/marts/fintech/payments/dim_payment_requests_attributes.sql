-- dim_payment_requests_attributes.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payment_request_id,
        external_id,
        treasury_id,
        assignee_per_country_user_id,
        -- Strings
        first_automation_status,
        last_automation_status,
        first_automation_result_message,
        last_automation_result_message,
        first_automation_result_name,
        last_automation_result_name,
        first_automation_result_reason,
        last_automation_result_reason,
        first_automation_result_error_code,
        last_automation_result_error_code,
        first_automation_result,
        last_automation_result,
        assignee_id,
        -- Numerics
        number_of_retries,
        -- Booleans
        is_payment_retried,
        is_debit_confirmed,
        is_earned_wage_access,
        -- Dates
        -- Timestamps
        request_initiated_at,
        request_completed_at,
        request_first_retried_at,
        request_last_retried_at,
        first_execution_date,
        last_execution_date,
        debit_confirmed_at
        -- JSON
    from {{ ref('int_payment_requests_attributes') }}
)

select *
from final

-- eor_employee_post_onboarding_tasks.sql
{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        -- IDs
        unique_key,
        eor_contract_id,

        -- Strings
        task_name,
        task_status,

        --Timestamps
        updated_at

    from
        {{ ref('int_eor_employee_post_onboarding_tasks') }}
)

select *
from final

-- stg_deel_payments__payment_automations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_automation_id,
        payment_id,
        -- Strings
        status,
        result['message']::string as automation_result_message,
        result['name']::string as automation_result_name,
        result['reason']::string as automation_result_reason,
        -- Numerics

        -- Booleans
        is_initial_automation,
        is_dry_run,
        -- Dates
        initiation_date,
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
            as result
    from {{ source('deel_payments', 'payment_automations') }}
    where
        _fivetran_deleted = false
)

select *
from final

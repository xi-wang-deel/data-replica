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
        result['err']['code']::string as automation_result_error_code,
        -- Numerics

        -- Booleans
        is_initial_automation,
        is_dry_run,
        -- Dates
        initiation_date,
        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        -- Semi-structured data
        parse_json(result) as result
    from {{ source('deel_payments_stream', 'payment_automations') }}
    where
        "_meta/op" != 'd'
)

select *
from final

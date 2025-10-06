-- stg_webhooks_stream__timesheet_report

{{
  config(
    materialized = 'view',
    schema = 'webhooks_stream',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        "_meta/webhookId" as webhook_id,

        -- IDs
        "content/contract_id" as contract_id,
        "content/payroll_cycle_id" as payroll_cycle_id,

        -- Strings
        "content/data_source" as data_source,
        "content/interpretation_category" as interpretation_category,
        source_system,
        "content/event_type" as event_type,
        environment,

        -- Numerics
        "content/records_count" as records_count,

        -- Booleans

        -- Dates

        -- Timestamps
        event_timestamp,
        flow_published_at,

        -- Semi-structured data
        flow_document

        -- Other

    from {{ source('webhooks_stream', 'timesheet-report') }}
)

select *
from final

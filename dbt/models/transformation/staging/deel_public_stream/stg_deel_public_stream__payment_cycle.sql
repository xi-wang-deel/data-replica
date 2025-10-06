-- stg_deel_public_stream__payment_cycle

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as payment_cycle_id,

        -- IDs
        organization_id,
        public_id,
        contract_id,

        -- Strings
        "_meta/op" as meta_op,
        status,
        reference,

        -- Numerics

        -- Booleans
        is_reminder_sent,
        completed_by_amendment,
        disable_withholding_tax,

        -- Dates
        start_plain_date,
        end_plain_date,

        -- Timestamps

        -- Semi-structured data


        -- Other
        invoice_issue_date,
        "start" as payment_cycle_start,
        updated_at,
        due as due_at,
        created_at,
        end as payment_cycle_end,
        flow_published_at

    from {{ source('deel_public_stream', 'payment_cycle') }}
    where meta_op != 'd'
)

select *
from final

-- stg_deel_public__payment_cycle.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_cycle_id,
        contract_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans
        is_reminder_sent,
        disable_withholding_tax,
        completed_by_amendment,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        "START" as start_at,
        end as end_at,
        due as due_at,
        invoice_issue_date as issue_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_public', 'payment_cycle') }}
    where _fivetran_deleted = false
)

select *
from final

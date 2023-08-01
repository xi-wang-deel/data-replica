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
        id as payment_cycle_id,
        contract_id,

        is_reminder_sent,
        status,
        disable_withholding_tax,
        completed_by_amendment,

        "START" as start_at,
        end as end_at,
        due as due_at,
        invoice_issue_date as issue_at,

        created_at,

        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'payment_cycle') }}
    where _fivetran_deleted = false
)

select *
from final

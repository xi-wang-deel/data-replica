--  stg_deel_public__cor_provider_signature_events.sql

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
        id as cor_provider_signature_event_id,
        approver_user_id,
        approval_id,
        work_statement_id,
        contract_id,

        -- Strings
        lower(approval_type) as approval_type,

        -- Booleans
        is_amendment,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'cor_provider_signature_events') }}
    where
        _fivetran_deleted = false
)

select *
from final

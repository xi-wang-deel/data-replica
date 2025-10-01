-- stg_zendesk_support_deel__ticket_macro_reference.sql

{{ config(
    materialized = 'incremental',
    incremental_strategy = 'delete+insert',
    transient = false,
    unique_key = 'ticket_macro_reference_id',
    schema = 'zendesk_support',
    on_schema_change = 'sync_all_columns',
    tags = ['zendesk_support']
) }}

with ticket_audit_events as (
    select
        -- IDs
        id as ticket_macro_reference_id,
        macro_id,

        -- Timestamps
        created as created_at
    from {{ source('zendesk_support', 'ticket_macro_reference') }}
)

select
    ticket_macro_reference_id,
    macro_id,
    created_at
from ticket_audit_events

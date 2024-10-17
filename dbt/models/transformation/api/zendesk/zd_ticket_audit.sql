{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_zendesk',
    tags = ['zendesk_api_audits'],
    unique_key = 'audit_key',
) }}

select
    audit_id,
    ticket_id,
    author_id,
    channel,
    created_at,
    {{ dbt_utils.generate_surrogate_key(['audit_id', 'ticket_id']) }} as audit_key
from
    {{ source('api', 'zd_ticket_audit') }}

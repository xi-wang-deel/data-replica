{{config(
    materialized = "incremental",
    schema = "zendesk",
    tags = ["zendesk_api"],
    unique_key = "audit_key",
)}}

select
    audit_id,
    ticket_id,
    message_id,
    client,
    machine_generated,
    json_email_identifier,
    raw_email_identifier,
    location,
    longitude,
    latitude,
    ip_address,
    {{ dbt_utils.surrogate_key(['audit_id', 'ticket_id']) }} as audit_key
from
    {{ source('api', 'zd_ticket_audit_metadata') }}
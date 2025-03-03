-- stg_api__zendesk_audit_logs.sql

{{ config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
) }}

select
    -- IDs
    id,
    actor_id,
    source_id,

    -- Strings
    action,
    change_description,
    ip_address,
    source_label,
    url,
    source_type,
    actor_name,
    _audit_created_by as audit_created_by,


    -- Numerics

    -- Booleans


    -- Dates

    -- Timestamps
    created_at,
    _audit_created_date as audit_created_at

    -- Semi-structured data

from {{ source('api','zd_ticket_audit_logs') }}

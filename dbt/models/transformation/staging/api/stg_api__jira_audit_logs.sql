-- stg_api__jira_audit_logs.sql

{{ config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
) }}

select
    -- IDs
    id,
    authorkey as author_key,
    authoraccountid as author_account_id,

    -- Strings
    remoteaddress as remote_address,
    eventsource as event_source,
    category,
    summary,
    description,
    _audit_created_by as audit_created_by,


    -- Numerics


    -- Booleans


    -- Dates

    -- Timestamps
    created as created_at,
    _audit_created_date as audit_created_at,

    -- Semi-structured data
    objectitem as object_item,
    associateditems as associated_items,
    changedvalues as changed_values

from {{ source('api','jira_audit_logs') }}

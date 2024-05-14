-- stg_deel_amendments__amendments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_amendments',
    tags = ['hourly']
  )
}}

select

    -- IDs
    id as amendment_id,
    contract_oid,
    signed_by_client_profile_id,
    signed_by_worker_profile_id,

    -- Strings
    status as amendment_status,
    change_reason,
    file_key,
    client_signature,
    worker_signature,


    -- Timestamps
    worker_signed_at,
    client_signed_at,
    effective_date,
    created_at,
    updated_at,
    deleted_at,

    -- Variants
    exhibit_data

from {{ source('deel_amendments', 'amendments') }}
where not _fivetran_deleted and deleted_at is null

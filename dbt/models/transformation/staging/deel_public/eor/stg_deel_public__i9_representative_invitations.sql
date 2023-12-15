-- stg_deel_public__i9_representative_invitations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'id',
    tags = ['hourly']
  ) }}

with final as (
    select
    -- IDs
    id as representative_invitation_id,
    contract_id,

    -- Strings
    name,
    email,
    code,

    -- Numerics

    -- Booleans
    _fivetran_deleted,

    -- Dates
    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data

    from {{ source('deel_public', 'i9_representative_invitations') }}
    where _fivetran_deleted = false
)

select *
from final

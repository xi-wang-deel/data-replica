{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    --primarykey
    id as document_id,

    --ids
    requirement_id as contract_requirement_id,
    profile_id,

    --timestamps
    created_at,
    updated_at,
    _fivetran_synced,
    _fivetran_deleted,

    --semi structured data
    metadata

from {{ source('deel_public', 'employee_document_data') }}
where _fivetran_deleted = false
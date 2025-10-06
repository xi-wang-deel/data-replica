-- stg_deel_public__employee_document_data

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        --primarykey
        id as document_id,

        --ids
        requirement_id as contract_requirement_id,
        profile_id,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced,
        "_meta/op" = 'd' as _fivetran_deleted,

        --semi structured data
        metadata

    from {{ source('deel_public_stream', 'employee_document_data') }}
    where "_meta/op" != 'd'
)

select *
from final

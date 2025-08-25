-- stg_deel_integrations__resources.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        id as resource_id,
        public_id as resource_uuid,
        integration_id,

        -- Strings
        lower(status) as resource_status,
        lower(type) as resource_type,

        -- Booleans
        "_meta/op" = 'd' as is_fivetran_deleted,

        -- Timestamps
        created_at::timestamp_tz as resource_created_at,
        updated_at::timestamp_tz as resource_updated_at,
        iff("_meta/op" = 'd' = true, _record_merged_at::timestamp_tz, null) as resource_deleted_at,  -- used as proxy since source table doesn't have deleted_at
        _record_merged_at::timestamp_tz as fivetran_synced_at,

        -- Semi-structured data
        parse_json(data) as data_json

    from {{ source('deel_integrations_stream', 'resources') }}

)

select * from final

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
        _fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        created_at as resource_created_at,
        updated_at as resource_updated_at,
        iff(is_fivetran_deleted = true, _fivetran_synced, null) as resource_deleted_at,  -- used as proxy since source table doesn't have deleted_at
        _fivetran_synced as fivetran_synced_at,

        -- Semi-structured data
        data as data_json

    from {{ source('deel_integrations', 'resources') }}

)

select * from final

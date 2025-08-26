-- stg_deel_integrations__integration_schemas.sql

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
        id as integration_schema_id,
        public_id as integration_schema_uuid,
        organization_id,

        -- Strings
        lower(name) as integration_name,
        lower(type) as integration_type,

        -- Numerics
        active_integrations as daily_num_active_integrations,

        -- Booleans
        _fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        created_at as integration_schema_created_at,
        updated_at as integration_schema_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_integrations', 'integration_schemas') }}
    where is_fivetran_deleted = false

)

select * from final

-- stg_deel_integrations__integration_schemas.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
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
        lower(slug) as integration_slug,
        lower(type) as integration_type,
        case
            when integration_slug in ('outlook-calendar', 'google-calendar') then 'deel'
            when integration_type in ('api_oauth2', 'api_token') then 'partner'
            else 'deel'
        end as built_by,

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

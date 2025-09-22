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
        "_meta/op" = 'd' as is_fivetran_deleted,

        -- Timestamps
        created_at::timestamp_tz as integration_schema_created_at,
        updated_at::timestamp_tz as integration_schema_updated_at,
        _record_merged_at::timestamp_tz as fivetran_synced_at

    from {{ source('deel_integrations_stream', 'integration_schemas') }}
    where "_meta/op" != 'd'

)

select * from final

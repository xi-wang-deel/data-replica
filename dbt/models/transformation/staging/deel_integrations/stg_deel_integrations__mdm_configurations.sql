-- stg_deel_integrations__mdm_configurations.sql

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
        id as mdm_configuration_id,
        integration_schema_id,
        integrations_id as integration_id,
        organization_id,
        tenant_id,

        -- Strings
        lower(trim(feature_name)) as feature_name,

        -- Booleans
        is_enabled,
        is_managed,

        -- Timestamps
        created_at::timestamp as created_at,
        disabled_at::timestamp as disabled_at,
        enabled_at::timestamp as enabled_at,
        flow_published_at::timestamp as flow_published_at,
        updated_at::timestamp as updated_at
    from {{ source('deel_integrations_stream', 'mdm_configurations') }}
    -- Remove soft deleted rows
    where "_meta/op" != 'd'
)

select *
from final

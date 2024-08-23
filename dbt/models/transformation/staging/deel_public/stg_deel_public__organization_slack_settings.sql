-- stg_deel_public__organization_slack_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as organization_slack_settings_id,
        organization_id,
        slack_channel_id,

        -- Strings
        slack_channel_name,

        -- Numerics
        node as slack_node,

        -- Booleans
        is_support_enabled,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'organization_slack_settings') }}
    where _fivetran_deleted = false
)

select *
from final

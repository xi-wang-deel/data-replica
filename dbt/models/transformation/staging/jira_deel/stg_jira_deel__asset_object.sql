-- stg_jira_deel__asset_object

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select

        -- IDs
        id as asset_object_id,
        workspace_id as asset_object_workspace_id,
        object_type_id as asset_object_type_id,

        -- Strings
        key as asset_object_key,
        link as asset_object_link,
        label as asset_object_label,
        name as asset_object_name,
        concat(asset_object_workspace_id, ':', asset_object_id) as asset_object_value,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created as created_at,
        updated as updated_at,
        to_timestamp(timestamps / 1000) as asset_object_event_ts,
        _fivetran_synced

        -- Semi-structured data

    from
        {{ source('jira','asset_object') }}
)

select *
from final

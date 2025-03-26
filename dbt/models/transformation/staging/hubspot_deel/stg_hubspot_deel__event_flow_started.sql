-- stg_hubspot_deel__event_flow_started

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as event_id,
        objectid as hubspot_id,

        -- Strings
        lower(property_ue_flow_name) as event_flow_name,
        lower(property_ue_project_name) as event_project_name,
        lower(property_ue_step_name) as event_step_name,

        -- Timestamps
        occurredat as event_at

    from {{ source('hubspot_deel_data_share', 'events_flow_started_1757948') }}
)

select * from final

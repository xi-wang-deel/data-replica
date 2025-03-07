-- stg_deel_integrations__oauth2_events

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['daily']
  )
}}

with final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'event_type_id', 'organization_id']) }} as unique_key,
        id::varchar as event_id,
        event_type_id::varchar as event_type_id,
        organization_id::varchar as organization_id,

        -- Strings
        -- Numerics
        -- Booleans
        _fivetran_deleted as is_deleted,
        -- Dates

        -- Timestamps
        created_at::timestamp as event_created_at,
        updated_at::timestamp as event_updated_at,
        _fivetran_synced::timestamp as fivetran_synced_at,

        -- Semi-structured data
        data as data_json,
        payload as payload_json

    from {{ source('deel_integrations', 'raw_events') }}

)

select *
from final

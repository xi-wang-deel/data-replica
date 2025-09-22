-- stg_deel_integrations__oauth2_event_types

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
        id::varchar as event_type_id,

        -- Strings
        name as event_name,
        module_name as event_module_name,
        module_label as event_module_label,
        description as event_description,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at,
        _record_merged_at::timestamp as fivetran_synced_at

        -- Semi-structured data
    from {{ source('deel_integrations_stream', 'event_types') }}
    where "_meta/op" != 'd'

)

select *
from final

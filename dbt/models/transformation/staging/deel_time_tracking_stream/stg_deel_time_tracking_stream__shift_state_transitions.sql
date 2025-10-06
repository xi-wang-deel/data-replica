-- stg_deel_time_tracking_stream__shift_state_transitions

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking_stream',
    tags = ['ddd_source', 'estuary_staging'],
    enabled = false,
  )
}}

with final as (
    select
        -- Primary Key
        id as shift_state_transition_id,

        -- IDs
        shift_id,
        public_id,

        -- Strings
        "to" as shift_to,
        "_meta/op" as meta_op,
        "from" as shift_from,
        profile_type,

        -- Numerics
        created_by,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        created_at

    from {{ source('deel_time_tracking_stream', 'shift_state_transitions_live') }}
    where "_meta/op" != 'd'
)

select *
from final

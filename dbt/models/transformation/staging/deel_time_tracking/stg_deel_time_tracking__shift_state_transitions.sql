-- stg_deel_time_tracking__shift_state_transitions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_tracking',
    tags = ['hourly']
) }}

with final as (
    select

        -- IDs
        id as shift_state_transition_id,
        public_id,
        shift_id,
        created_by as created_by_profile_id,

        -- Strings
        "from" as from_state,
        "to" as to_state,
        profile_type,

        -- Timestamps
        created_at::timestamp_tz as created_at

    from {{ source('deel_time_tracking_stream', 'shift_state_transitions') }}
    where "_meta/op" != 'd'
)

select *
from final

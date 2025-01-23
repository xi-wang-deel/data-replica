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
        "FROM" as from_state,
        "TO" as to_state,
        profile_type,

        -- Timestamps
        created_at


    from {{ source('deel_time_tracking', 'shift_state_transitions') }}
    where _fivetran_deleted = false
)

select *
from final

-- stg_deel_public__task_call_to_actions

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as task_call_to_action_id,

        -- IDs
        task_id,

        -- Strings
        custom_internal_route,
        label,
        route,
        custom_route

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'task_call_to_actions') }}
    where "_meta/op" != 'd'
)

select *
from final

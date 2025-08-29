-- stg_deel_time_off_stream__time_off_types

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- IDs
        id::string as ID,
        id::string as time_off_type_id,
        policy_id::string as policy_id,
        uid::varchar as uid,

        -- Strings
        "_meta/op" as meta_op,
        name as time_off_type,
        description,

        -- Numerics

        -- Booleans
        allow_half_day as can_allow_half_day,
        allow_unpaid_time_off as can_allow_unpaid_time_off,
        require_description as requires_description,
        require_attachment as requires_attachment,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,

    from {{ source('deel_time_off_stream', 'time_off_types') }}
    where "_meta/op" != 'd'
)

select *
from final

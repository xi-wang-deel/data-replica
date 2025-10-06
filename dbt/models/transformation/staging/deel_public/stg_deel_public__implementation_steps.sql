-- stg_deel_public__implementation_steps.sql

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
        id as implementation_step_id,

        -- Strings
        type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'implementation_steps') }}
    where "_meta/op" != 'd'
)

select *
from final

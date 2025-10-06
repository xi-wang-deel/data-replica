-- stg_deel_eor_experience__termination_statuses.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select

        --primary key
        id as status_id,

        --strings
        name,
        friendly_name

    from {{ source('deel_eor_experience_stream', 'termination_statuses') }}
    where "_meta/op" != 'd'
)

select *
from final

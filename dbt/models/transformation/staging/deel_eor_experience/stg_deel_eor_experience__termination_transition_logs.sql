-- stg_deel_eor_experience__termination_transition_logs.sql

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
        id as transition_log_id,

        --ids
        previous_status_id,
        next_status_id,
        termination_flow_id,
        profile_id,

        --strings
        transition_step as termination_transition_step,

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

    from {{ source('deel_eor_experience_stream', 'termination_transition_logs') }}
    where "_meta/op" != 'd'
)

select *
from final

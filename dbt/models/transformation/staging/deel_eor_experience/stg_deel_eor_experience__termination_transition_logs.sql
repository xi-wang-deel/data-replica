{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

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
    created_at,
    updated_at

from {{ source('deel_eor_experience', 'termination_transition_logs') }}
where _fivetran_deleted = false
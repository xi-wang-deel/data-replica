-- stg_deel_eor_experience__amendment_transition_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select

        --primary key
        id as transition_log_id,

        --ids
        amendment_flow_id,
        previous_status_id,
        next_status_id,

        --strings
        transition,

        --timestamps
        created_at

    from {{ source('deel_eor_experience', 'amendment_transition_logs') }}
    where _fivetran_deleted = false
)

select *
from final

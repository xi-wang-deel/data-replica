-- stg_deel_eor_experience__amendment_statuses.sql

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
        id as status_id,
        parent_id,

        --strings
        name,
        friendly_name,
        client_status,

        --numerics
        admin_index,

        --booleans
        show_admin_filter,
        is_actionable_queue

    from {{ source('deel_eor_experience', 'amendment_statuses') }}
    where _fivetran_deleted = false
)

select *
from final

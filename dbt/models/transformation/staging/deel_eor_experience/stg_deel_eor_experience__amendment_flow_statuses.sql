-- stg_deel_eor_experience__amendment_flow_statuses.sql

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
        id as amendment_flow_status_id,

        --ids
        amendment_flow_id,
        amendment_status_id,

        --timestamps
        created_at


    from {{ source('deel_eor_experience', 'amendment_flow_statuses') }}
    where _fivetran_deleted = false
)

select *
from final

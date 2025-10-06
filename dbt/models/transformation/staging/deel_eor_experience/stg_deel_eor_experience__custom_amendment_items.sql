-- stg_deel_eor_experience__custom_amendment_items

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
  )
}}

with final as (
    select

        --primary key
        id as custom_amendment_item_id,

        --ids
        amendment_flow_id,
        eor_contract_id,
        eor_sow_id,
        legal_ticket_id,

        --strings
        type,
        status,
        rejection_reason,
        description,

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,

        --semi structured data
        context

    from {{ source('deel_eor_experience_stream', 'custom_amendment_items') }}
    where "_meta/op" != 'd'
)

select *
from final

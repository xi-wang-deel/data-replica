-- stg_deel_eor_experience__custom_amendment_items.sql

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
        created_at,
        updated_at,

        --semi structured data
        context

    from {{ source('deel_eor_experience', 'custom_amendment_items') }}
    where _fivetran_deleted = false
)

select *
from final

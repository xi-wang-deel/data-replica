-- stg_deel_eor_experience__amendment_flow_items.sql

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
        id as amendment_item_id,

        --ids
        amendment_flow_id,

        --strings
        item,
        amendment_type,

        --numerics
        previous_value,
        new_value,

        --booleans
        is_admin_update

    from {{ source('deel_eor_experience_stream', 'amendment_flow_items') }}
    where "_meta/op" != 'd'
)

select *
from final

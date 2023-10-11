-- stg_deel_eor_experience__amendment_settings_items.sql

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
        id as amendment_item_id,

        --ids
        amendment_settings_id,

        --strings
        item,
        setting_type,

        --timestamps
        created_at,
        updated_at

    from {{ source('deel_eor_experience', 'amendment_settings_items') }}
    where _fivetran_deleted = false
)

select *
from final

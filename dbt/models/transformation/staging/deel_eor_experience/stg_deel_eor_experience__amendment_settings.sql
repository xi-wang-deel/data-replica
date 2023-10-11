-- stg_deel_eor_experience__amendment_settings.sql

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
        id as amendment_settings_id,

        --strings
        country,

        --booleans
        countersign_enabled,
        probation_removal_allowed,
        backdating_allowed,

        --timestamps
        created_at,
        updated_at

    from {{ source('deel_eor_experience', 'amendment_settings') }}
    where _fivetran_deleted = false
)

select *
from final

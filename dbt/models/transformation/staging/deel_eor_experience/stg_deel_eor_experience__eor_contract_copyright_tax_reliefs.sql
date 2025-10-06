-- stg_deel_eor_experience__eor_contract_copyright_tax_reliefs.sql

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
        id as eor_contract_copyright_tax_relief_id,

        --ids
        eor_contract_id,
        form_builder_submission_id,


        --strings
        status,

        --numerics
        tax_percentage,

        --booleans

        --dates

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        --semi structured data

    from {{ source('deel_eor_experience_stream', 'eor_contract_copyright_tax_reliefs') }}
    where "_meta/op" != 'd'
)

select *
from final

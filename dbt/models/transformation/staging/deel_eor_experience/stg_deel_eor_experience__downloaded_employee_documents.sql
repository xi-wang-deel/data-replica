-- stg_deel_eor_experience__downloaded_employee_documents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as downloaded_employee_document_id,
        eor_contract_id,

        -- Strings
        document_name,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        downloaded_at::timestamp_tz as downloaded_at

        -- Semi-structured data

    from
        {{ source('deel_eor_experience_stream', 'downloaded_employee_documents') }}
    where "_meta/op" != 'd'

)

select *
from final

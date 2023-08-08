-- stg_deel_public__worker_document_acknowledgements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as worker_document_acknowledgement_id,
        worker_document_requirement_id,
        hris_profile_id,
        profile_id,
        contract_id,

        -- Strings

        -- Numerics
        ip,


        -- Booeleans

        -- Dates

        -- Timestamps
        acknowledgement_date_time

    from {{ source('deel_public', 'worker_document_acknowledgements') }}
    where _fivetran_deleted = false
)

select *
from final

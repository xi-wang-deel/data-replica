--stg_deel_mobility__visa_applicant_documents.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id,
        applicant_id,
        visa_type_id,
        requirement_id,
        contractor_file_id,
        contract_id,

        --strings
        status,
        note,

        --numerics

        --dates
        expiration_date::date as expiration_date,

        --timestamps
        created_at,
        updated_at
    from {{ source('deel_mobility', 'visa_applicant_documents') }}
    where _fivetran_deleted = false
)

select *
from final

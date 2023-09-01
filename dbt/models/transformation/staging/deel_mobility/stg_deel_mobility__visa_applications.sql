--stg_deel_mobility__visa_applications.sql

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
        company_id,
        contract_id,

        --strings
        status,

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'visa_applications') }}
    where _fivetran_deleted = false
)

select *
from final

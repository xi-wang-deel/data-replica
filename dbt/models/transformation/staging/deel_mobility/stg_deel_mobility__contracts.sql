--stg_deel_mobility__contracts.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id,
        company_id,
        client_id,
        applicant_id,
        contract_id as contract_oid,

        --strings
        job_title,
        job_description,
        currency,
        work_country,

        --numerics
        salary,

        --dates
        start_date,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'contracts') }}
    where _fivetran_deleted = false
)

select *
from final

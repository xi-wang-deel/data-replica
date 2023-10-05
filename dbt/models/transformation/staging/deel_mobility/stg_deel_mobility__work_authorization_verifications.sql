--stg_deel_mobility__work_authorization_verifications.sql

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
        agent_id,
        customer_success_id,
        employee_experience_id,
        contract_id,

        --strings
        status,
        type,

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'work_authorization_verifications') }}
    where _fivetran_deleted = false
)

select *
from final

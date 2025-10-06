--stg_deel_mobility__visa_immigration_assessments.sql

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
        note,
        type as via_type,

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'visa_immigration_assessments') }}
    where _fivetran_deleted = false
)

select *
from final

--stg_deel_mobility__work_authorization_verifications.sql

{{ config(
    materialized = "view",
    schema = "deel_mobility",
    tags = ["hourly", "transform"]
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

        --strings
        status,

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ active_snapshot('deel_mobility__work_authorization_verifications_snapshot') }}
)

select *
from final

--stg_deel_peo__peo_employees_benefits.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_employee_benefit_id,
        peo_contract_id,
        prism_employee_id,
        prism_client_id,
        organization_id,

        -- Strings
        benefit_name,
        provider_name,
        plan_name,
        status,

        -- Numerics
        premium_cost,
        percentage,
        employee_contribution,
        total_contribution,

        -- Dates
        coverage_start_date,
        coverage_end_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_peo', 'peo_employees_benefits') }}
    where _fivetran_deleted = false
)

select *
from final

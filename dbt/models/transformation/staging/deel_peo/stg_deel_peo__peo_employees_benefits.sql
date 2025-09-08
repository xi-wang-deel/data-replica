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
        premium_cost::number as premium_cost,
        percentage,
        employee_contribution::number as employee_contribution,
        total_contribution::number as total_contribution,

        -- Dates
        coverage_start_date,
        coverage_end_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_peo_stream', 'peo_employees_benefits') }}
    where "_meta/op" != 'd'
)

select *
from final

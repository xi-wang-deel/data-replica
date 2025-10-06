-- stg_deel_benefits__benefit_provider_plans.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as ba_benefit_provider_plan_id,
        ba_benefit_provider_id,
        -- Strings
        name,
        policy_number,
        description,
        -- Numerics
        try_to_number(employee_contribution_value::varchar) as employee_contribution_value,
        try_to_number(employee_max_contribution::varchar) as employee_max_contribution,
        try_to_number(employee_min_contribution::varchar) as employee_min_contribution,
        try_to_number(client_contribution_value::varchar) as client_contribution_value,
        try_to_number(client_min_contribution::varchar) as client_min_contribution,
        try_to_number(client_max_contribution::varchar) as client_max_contribution,
        employee_contribution_type,
        client_contribution_type,
        -- Booleans
        allows_dependents as does_allow_dependents,
        is_hsa_compatible,
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        -- Semi-structured data
        {{ fivetran_estuary_variant_mapping('provider_information') }} as provider_information
    from {{ source('deel_benefits_stream', 'benefit_provider_plans') }}
    where "_meta/op" != 'd'
)

select *
from final

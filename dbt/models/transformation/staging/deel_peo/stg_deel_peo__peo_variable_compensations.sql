--stg_deel_peo__peo_variable_compensations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_variable_compensation_id,
        peo_contract_id,
        public_id as variable_compensation_public_id,
        organization_id,

        -- Strings
        title as variable_compensation_title,
        incentive_plan_details,
        rate_type,
        timeline,

        -- Numerics
        amount as compensation_amount,

        -- Booleans
        has_incentive_plan,

        -- Dates
        effective_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('deel_peo', 'peo_variable_compensations') }}
    where _fivetran_deleted = false
)

select *
from final

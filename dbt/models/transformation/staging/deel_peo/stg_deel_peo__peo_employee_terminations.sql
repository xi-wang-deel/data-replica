--stg_deel_peo__peo_employee_terminations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_employee_termination_id,
        public_id,
        peo_contract_id,
        termination_impact_id,

        -- Strings
        reason,
        type,
        status,
        eligible_for_rehire,
        eligible_for_rehire_reason,

        -- Booleans
        has_informed_employee,
        is_sensitive,

        -- Dates
        desired_contract_end_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_peo', 'peo_employee_terminations') }}
    where _fivetran_deleted = false
)

select *
from final

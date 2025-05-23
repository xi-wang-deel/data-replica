-- stg_deel_payroll_inputs_core__payroll_component_category_units.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_inputs_core',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as payroll_component_category_unit_id,
        payroll_component_sub_category_id::string as payroll_component_sub_category_id,

        -- Strings
        unit_of_measure::string as allowed_unit_of_measure

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ source('deel_payroll_inputs_core', 'payroll_component_category_units') }}
    where _fivetran_deleted = false
)

select *
from final

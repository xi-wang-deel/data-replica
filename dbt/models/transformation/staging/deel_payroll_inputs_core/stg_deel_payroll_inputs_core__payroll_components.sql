-- stg_deel_payroll_inputs_core__payroll_components.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_inputs_core',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as payroll_component_id,
        public_id,
        withholding_treatment_id,
        organization_id,
        legal_entity_id,
        g2n_input_column_id,
        payroll_component_sub_category_id::string as payroll_component_sub_category_id,

        -- Strings
        title,
        unit_of_measure,
        payroll_treatment_description,
        source::string as payroll_component_type,

        -- Numerics
        -- Booleans
        enabled as is_enabled,
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_inputs_core', 'payroll_components') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

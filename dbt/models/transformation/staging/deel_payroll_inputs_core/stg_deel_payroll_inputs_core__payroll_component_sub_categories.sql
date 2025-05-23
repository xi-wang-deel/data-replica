-- stg_deel_payroll_inputs_core__payroll_component_sub_categories.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_inputs_core',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as payroll_component_sub_category_id,
        payroll_component_category_id::string as payroll_component_category_id,
        public_id::string as public_id,

        -- Strings
        label::string as sub_category_label,

        -- Numerics
        "ORDER" as sub_category_order,

        -- Booleans
        -- Dates
        -- Timestamps
        created_at as sub_category_created_at

        -- Semi-structured data

    from {{ source('deel_payroll_inputs_core', 'payroll_component_sub_categories') }}
    where _fivetran_deleted = false
)

select *
from final

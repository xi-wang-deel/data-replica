-- stg_deel_payroll_inputs_core__payroll_component_categories.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_inputs_core',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as payroll_component_category_id,
        public_id::string as public_id,

        -- Strings
        label::string as category_label,
        type::string as category_type,

        -- Numerics
        "order" as category_order,

        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as category_created_at

        -- Semi-structured data

    from {{ source('deel_payroll_inputs_core_stream', 'payroll_component_categories') }}
    where "_meta/op" != 'd'
)

select *
from final

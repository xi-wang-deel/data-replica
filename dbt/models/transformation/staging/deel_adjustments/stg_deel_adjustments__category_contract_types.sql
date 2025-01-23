-- stg_deel_adjustments__category_contract_types

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_type_id,
        adjustment_category_id,
        -- Strings
        contract_type,
        payroll_report_column_system_name,
        -- Numerics
        -- Booleans
        attachment_required as is_attachment_required
    -- Dates
    -- Timestamps
    -- Semi-structured data
    from
        {{ source('deel_adjustments', 'adjustment_category_contract_types') }}
    where _fivetran_deleted = false
)

select *
from final

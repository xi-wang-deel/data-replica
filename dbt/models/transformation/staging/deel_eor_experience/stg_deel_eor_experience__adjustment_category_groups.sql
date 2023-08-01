-- stg_deel_eor_experience__adjustment_category_groups.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as adjustment_category_group_id,

        -- Strings
        label as adjustment_category_group_name,
        payroll_report_column_system_name
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ source('deel_eor_experience', 'adjustment_category_groups') }}
    where _fivetran_deleted = false
)

select *
from final

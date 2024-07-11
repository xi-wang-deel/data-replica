-- stg_deel_ops_workbench__custom_field_values.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as custom_value_id,
        custom_field_configuration_id,
        task_id,

        -- Strings
        coalesce(value::text, amount_value::text, dropdown_multi_select_value::text, date_value::text) as custom_value,
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data
        replacements
    from {{ source('deel_ops_workbench', 'custom_field_values') }}
    where _fivetran_deleted = false
)

select *
from final

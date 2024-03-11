-- stg_deel_ops_workbench__custom_field_configurations.sql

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
        id as custom_field_configuration_id,
        task_configuration_id,

        -- Strings
        name as custom_field_name,
        type as custom_field_type,
        mandatory_level,
        reference,
        redirect_to_url,

        -- Numerics
        -- Booleans
        is_editable,
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data
        dropdown_values
    from {{ source('deel_ops_workbench', 'custom_field_configurations') }}
    where _fivetran_deleted = false
)

select *
from final

-- int_ops_workbench_custom_fields

{{ config(
    materialized = 'table',
    unique_key = 'task_id',
    schema = 'connectivity',
    tags = ['workbench_live']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['config.custom_field_configuration_id', 'field_value.task_id']) }} as unique_key,
        config.custom_field_configuration_id,
        config.task_configuration_id,
        field_value.task_id,
        field_value.custom_value_id,

        -- Strings
        config.custom_field_name,
        config.dropdown_values::text as dropdown_values,
        config.custom_field_type,
        config.mandatory_level,
        config.reference,
        config.redirect_to_url,
        field_value.custom_value,
        field_value.replacements::text as replacements,

        -- Numerics
        -- Booleans
        config.is_editable,
        -- Dates

        -- Timestamps
        config.created_at as custom_field_created_at,
        config.updated_at as custom_field_updated_at,
        field_value.created_at as custom_value_created_at,
        field_value.updated_at as custom_value_updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_ops_workbench__custom_field_configurations') }} as config
        left join
            {{ ref('stg_deel_ops_workbench__custom_field_values') }} as field_value
            on config.custom_field_configuration_id = field_value.custom_field_configuration_id
)

select *
from final

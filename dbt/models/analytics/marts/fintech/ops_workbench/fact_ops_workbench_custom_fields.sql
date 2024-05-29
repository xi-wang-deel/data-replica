-- fact_ops_workbench_custom_fields.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_ops_workbench',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['custom_field_configuration_id' , 'custom_value_id']) }} as surrogate_primary_key,
        custom_field_configuration_id,
        task_configuration_id,
        task_id,
        custom_value_id,

        -- Strings
        custom_field_name,
        dropdown_values,
        custom_field_type,
        mandatory_level,
        reference,
        redirect_to_url,
        custom_value,
        replacements,

        -- Numerics
        -- Booleans
        is_editable,
        -- Dates

        -- Timestamps
        custom_field_created_at,
        custom_field_updated_at,
        custom_value_created_at,
        custom_value_updated_at

        -- Semi-structured data
    from {{ ref('int_ops_workbench_custom_fields') }}
)

select *
from final

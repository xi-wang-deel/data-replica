-- dim_employee_data_management_templates.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select
        -- IDs
        unique_key,
        template_id,
        template_data_point_id,
        data_point_id,

        -- Strings
        template_name,
        template_alias,
        display_order,
        dependency_condition_match_mode,
        data_point_label,
        data_point_alias,
        description,
        "DEFAULT" as default,
        validation_rule,
        validation_error_message,
        input_type,
        footnote,
        how_to_obtain_value_link,
        how_to_obtain_value_link_source_name,
        how_to_obtain_value_text,
        local_name,
        placeholder,
        validation_type,
        template_country,
        template_type,
        data_point_type,
        data_point_name,

        -- Numerics
        -- Booleans
        can_always_update_data_point_config,
        is_template_data_point_optional,
        persist_value,
        is_sensitive,

        -- Dates
        -- Timestamps
        template_created_at,
        template_data_point_created_at,
        template_data_point_updated_at,
        data_point_created_at,

        -- Semi-structured data
        meta,
        option_list_values

    from
        {{ ref('int_employee_data_management_templates') }}
)

select *
from final

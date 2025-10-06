-- int_employee_data_management_templates.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        -- Note: template_data_point_id is mostly unique, but has null edge cases because it doesn't correspond to any template_id. So use this unique_key
        {{ dbt_utils.generate_surrogate_key(['t.template_id', 'tdp.template_data_point_id', 'dp.data_point_id']) }} as unique_key,
        t.template_id,
        tdp.template_data_point_id,
        dp.data_point_id,

        -- Strings
        t.name as template_name,
        t.alias as template_alias,
        tdp.display_order,
        tdp.dependency_condition_match_mode,
        dp.label as data_point_label,
        dp.alias as data_point_alias,
        dp.description,
        dp.default,
        dp.validation_rule,
        dp.validation_error_message,
        dp.input_type,
        dp.footnote,

        -- For the following fields, template_data_points these columns but they seem to be all null or blank.
        -- So use these columns from data_points instead
        nullif(dp.how_to_obtain_value_link, '') as how_to_obtain_value_link,
        nullif(dp.how_to_obtain_value_link_source_name, '') as how_to_obtain_value_link_source_name,
        nullif(dp.how_to_obtain_value_text, '') as how_to_obtain_value_text,
        nullif(dp.local_name, '') as local_name,
        nullif(dp.placeholder, '') as placeholder,

        dp.validation_type,
        upper(split_part(t.alias, '_', 3)) as template_country,
        split_part(t.alias, '_', 2) as template_type,
        split_part(dp.alias, '_', 2) as data_point_type,
        split_part(dp.alias, '_', 4) as data_point_name,

        -- Numerics
        -- Booleans
        t.can_always_update_data_point_config,
        tdp.is_optional as is_template_data_point_optional,
        tdp.persist_value,
        dp.is_sensitive,

        -- Dates
        -- Timestamps
        t.created_at as template_created_at,
        tdp.created_at as template_data_point_created_at,
        tdp.updated_at as template_data_point_updated_at,
        dp.created_at as data_point_created_at,

        -- Semi-structured data
        t.meta,
        dp.option_list_values

    from
        {{ ref('stg_deel_employee_data_management__templates') }} as t
        left join {{ ref('stg_deel_employee_data_management__template_data_points') }} as tdp
            on t.template_id = tdp.template_id
        left join {{ ref('stg_deel_employee_data_management__data_points') }} as dp
            on tdp.data_point_id = dp.data_point_id
)

select *
from final

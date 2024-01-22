-- stg_deel_engine__rule_output_definitions.sql

{{ config(
    materialized = 'view',
    unique_key = 'rule_output_definition_id',
    schema = 'deel_engine',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as rule_output_definition_id,
        type_id,
        parent_id,
        ui_group_id,
        main_field_definition_id,

        -- Strings
        name as rule_output_definition_name,
        value_type,
        ui_order::string as ui_order,
        regex,
        min_value,
        max_value,
        min_length,
        prefix,
        suffix,
        label as rule_output_definition_label,
        value_label,
        hint,
        ui_column::string as ui_column,
        text_row_count::string as text_row_count,
        ts_type,

        -- Boolean
        required as is_required,
        currency as is_currency,
        is_overridable,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi structured data
        possible_values,
        sort,
        possible_units,
        visibility_condition

    from {{ source('deel_deel_engine', 'rule_output_definitions') }}
    where _fivetran_deleted = false
)

select *
from final

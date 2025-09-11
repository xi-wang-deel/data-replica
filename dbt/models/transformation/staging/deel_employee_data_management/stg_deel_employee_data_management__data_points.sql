-- stg_deel_employee_data_management__data_points.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employee_data_management',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        id as data_point_id,

        -- Strings
        label,
        alias,
        description,
        "DEFAULT" as default, --noqa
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

        -- Booleans
        sensitive as is_sensitive,

        -- Timestamps
        created_at::timestamp_tz as created_at,

        -- Semi-structured Data
        parse_json(option_list_values::varchar) as option_list_values
        -- meta

    from {{ source('deel_employee_data_management_stream', 'data_points') }}
    where "_meta/op" != 'd'

)

select *
from final

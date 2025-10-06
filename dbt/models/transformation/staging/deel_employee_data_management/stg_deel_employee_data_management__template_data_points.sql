-- stg_deel_employee_data_management__template_data_points.sql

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
        id as template_data_point_id,

        -- Strings
        data_point_id,
        template_id,
        footnote,
        how_to_obtain_value_link,
        how_to_obtain_value_link_source_name,
        how_to_obtain_value_text,
        local_name,
        placeholder,
        display_order,
        dependency_condition_match_mode,

        -- Booleans
        is_optional,
        persist_value,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_employee_data_management_stream', 'template_data_points') }}
    where "_meta/op" != 'd'

)

select *
from final

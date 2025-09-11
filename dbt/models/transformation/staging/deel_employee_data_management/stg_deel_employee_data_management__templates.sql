-- stg_deel_employee_data_management__templates.sql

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
        id as template_id,

        -- Strings
        name,
        alias,

        -- Booleans
        can_always_update_data_point_config,

        -- Timestamps
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(meta::varchar) as meta

    from {{ source('deel_employee_data_management_stream', 'templates') }}
    where "_meta/op" != 'd'

)

select *
from final

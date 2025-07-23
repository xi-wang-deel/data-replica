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
        created_at,

        -- Semi-structured data
        meta

    from {{ source('deel_employee_data_management', 'templates') }}
    where _fivetran_deleted = false

)

select *
from final

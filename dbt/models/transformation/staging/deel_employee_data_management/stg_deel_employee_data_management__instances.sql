-- stg_deel_employee_data_management__instances.sql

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
        id as instance_id,
        external_entity_id,
        templateid as template_id,

        -- Strings
        status,
        tenant,
        external_entity_type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured Data
        -- meta

    from {{ source('deel_employee_data_management_stream', 'instances') }}
    where "_meta/op" != 'd'

)

select *
from final

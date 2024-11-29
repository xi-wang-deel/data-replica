-- stg_deel_employee_data_management__instance_data_point_values.sql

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
        id as instance_data_point_value_id,
        data_point_id,
        instance_id,

        -- Strings
        value,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at

    from {{ source('deel_employee_data_management', 'instance_data_point_values') }}
    where _fivetran_deleted = false

)

select *
from final

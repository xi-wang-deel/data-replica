-- stg_api__captivateiq_employees.sql
{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as captivateiq_employee_id,

        -- Strings
        object,

        -- Numerics
        -- Booleans
        -- Dates
        start_date,
        end_date

        -- Timestamps

        -- Semi-structured data
    from {{ source('api', 'captivateiq_employees') }}
)

select *
from final

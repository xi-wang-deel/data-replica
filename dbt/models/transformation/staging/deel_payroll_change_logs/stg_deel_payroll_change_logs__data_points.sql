{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_change_logs',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as data_point_id,
    -- Strings
    path,
    schema_name,
    table_name,
    data_point_name
    -- Numerics
    -- Booleans
    -- Dates
    -- Timestamps
    -- Semi-structured data
from {{ source('deel_payroll_change_logs', 'data_points') }}
where _fivetran_deleted = false

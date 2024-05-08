-- stg_deel_employment__payroll_event_bulk_update_log.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_event_bulk_update_log_id,
        payroll_event_id,
        uploaded_by::string as uploader_id,

        -- Strings
        replace(uploaded_data['fileName'], '"', '') as file_name_uploaded,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_event_bulk_update_log') }}
    where _fivetran_deleted = false
)

select *
from final

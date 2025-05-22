-- stg_deel_benefits__open_enrollments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as open_enrollment_id,
        benefit_provider_id,
        -- Strings
        email_reminder_custom_message,
        -- Numerics
        -- Booleans
        send_email_reminders as should_send_email_reminders,
        is_processed,
        -- Dates
        -- Timestamps
        starts_at,
        ends_at,
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_benefits', 'open_enrollments') }}
    where _fivetran_deleted = false
)

select *
from final

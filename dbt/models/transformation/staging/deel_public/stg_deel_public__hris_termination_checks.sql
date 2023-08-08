-- stg_deel_public__hris_termination_checks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        termination_details_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_termination_marked_open,
        is_vacation_days_confirmed_with_client,
        is_severance_confirmed_with_icp,
        is_end_date_confirmed_with_client,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'hris_termination_checks') }}
    where _fivetran_deleted = false
)

select *
from final

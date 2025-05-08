-- stg_deel_employment__payroll_events_to_payment_packages

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as payroll_event_to_payment_package_id,

        -- IDs
        payroll_event_id,

        -- Strings
        payment_package_client_ref,
        package_name,
        currency,
        status,
        payout_type,

        -- Numerics

        -- Booleans
        has_been_updated,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at,
        due_date

        -- Semi-structured data

        -- Other

    from {{ source('deel_employment', 'payroll_events_to_payment_packages') }}
    where _fivetran_deleted = false
)

select *
from final

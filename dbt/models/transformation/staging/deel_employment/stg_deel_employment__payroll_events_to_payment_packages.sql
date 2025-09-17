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
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        due_date::timestamp_tz as due_date

        -- Semi-structured data

        -- Other

    from {{ source('deel_employment_stream', 'payroll_events_to_payment_packages') }}
    where "_meta/op" != 'd'
)

select *
from final

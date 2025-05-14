--stg_deel_payments__payment_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_package_id,
        payroll_event_id,
        client_ref,
        legal_entity_id,
        original_file_s3_key,
        s3_file_id,
        icp_id,
        -- Strings
        legal_entity_name,
        name,
        payment_type,
        payment_type_description,
        status,
        creation_reasons,
        creation_reasons_description,
        informational_status,
        -- Numerics

        -- Booleans

        automated_flow,
        -- Dates
        payroll_cycle_start,
        payroll_cycle_end,
        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payments', 'payment_packages') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

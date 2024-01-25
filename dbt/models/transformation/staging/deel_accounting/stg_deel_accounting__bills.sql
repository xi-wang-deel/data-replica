-- stg_deel_accounting__bills.sql

{{ config(
    materialized = 'view',
    schema = 'deel_accounting',
    tags = ['hourly']
) }}

with final as (

    select
        -- IDs
        id::varchar as bill_sync_attempt_id,
        integrationid::varchar as integration_id,
        iff(contains(invoiceref, 'deel'), replace(invoiceref, 'deel'), invoiceref)::varchar as invoice_id,

        -- Strings
        'bill' as sync_resource_type,
        lower(status) as sync_attempt_status,

        -- Booleans
        iff(sync_attempt_status = 'failed', true, false) as is_error,
        iff(sync_attempt_status = 'succeeded', true, false) as is_synced,

        -- Timestamps
        createdat::timestamp as sync_attempt_created_at,
        updatedat::timestamp as sync_attempt_updated_at,
        _fivetran_synced::timestamp as fivetran_synced_at

        -- Semi-structured data

    from {{ source('deel_accounting', 'bills') }}
    where _fivetran_deleted = false

)

select * from final

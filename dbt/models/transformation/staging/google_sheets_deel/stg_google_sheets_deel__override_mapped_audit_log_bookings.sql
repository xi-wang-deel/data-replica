-- stg_google_sheets_deel__override_mapped_audit_log_bookings.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily'],
    enabled = False
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'prepaid_contract', 'product', '_row']) }} as uid,
        *,
        _row as sheet_row

    from {{ source('google_sheets_inhouse_ingestion', 'override_mapped_audit_log_bookings') }}
)

select *
from final

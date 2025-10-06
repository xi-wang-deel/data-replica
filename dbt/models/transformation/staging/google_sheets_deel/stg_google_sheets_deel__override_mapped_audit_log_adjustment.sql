-- stg_google_sheets_deel__override_mapped_audit_log_adjustment.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily'],
    enabled = False
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['_row']) }} as uid,
        _row as sheet_row,
        organization_id,
        account_id,
        credited_owner_id,
        revenue_stream_id,
        contract_id,

        -- Strings
        crediting_value_rule,
        credit_status,
        crediting_role,
        contract_category,

        -- Numeric
        credited_arr,
        credited_mrr,

        -- Boolean
        is_primary_territory,

        -- Dates
        credit_at,
        crediting_window_start,
        crediting_window_end,
        crediting_month
    from {{ source('google_sheets_inhouse_ingestion', 'override_mapped_audit_log_adjustment') }}
)

select * from final

-- stg_deel_public__hourly_report_expense.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key
        id::string as hourly_report_id,

        -- Foreign Keys
        contract_id::string as contract_id,
        invoice_id,
        shield_source_invoice_id,
        shield_source_contract_id,
        reporter_id as reporter_profile_id,
        reviewer_profile_id,
        remover_profile_id,
        deposit_id,
        payment_cycle_id,
        recurring_report_id,
        invoice_report_category_id,

        -- Strings
        description,
        status,
        currency,
        filename,
        title,
        review_reason,
        type,
        delete_reason,

        -- Numerics
        try_to_numeric(bonus::varchar, 38, 2) as bonus_amount,
        try_to_numeric(amount::varchar, 38, 2) as amount,
        try_to_numeric(total::varchar, 38, 2) as total,
        try_to_numeric(revenue::varchar, 38, 2) as revenue,
        try_to_numeric(deel_commission::varchar, 38, 2) as deel_commission,

        -- Booleans
        confirmed as is_confirmed,

        -- Dates
        -- Timestamps
        "when"::timestamp_ntz as reported_at,
        reviewed_at::timestamp_tz as reviewed_at,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        null::variant as accounting_integrations_data
    from {{ source('deel_public_stream', 'hourly_report') }}
    where lower(type) = 'expense'
)

select *
from final

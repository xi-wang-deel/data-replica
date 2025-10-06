-- stg_deel_public__expense_requests.sql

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
        id as expense_request_id,
        contract_id,
        decided_by_profile_id,
        payroll_event_id,
        expense_category_id,
        approved_category_id,
        public_id,

        -- Strings
        description,
        vendor_name,
        name,
        decision_reason,
        status,
        receipt_currency,

        -- Numerics
        vat_rate_percentage,
        vat_amount_in_entity_currency,
        vat_amount_in_receipt_currency,
        receipt_amount_in_entity_currency,
        approved_amount_in_entity_currency,
        receipt_amount,

        -- Booleans
        is_business_expense,

        -- Timestamps
        receipt_date,
        decided_at,
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_public', 'expense_requests') }}
    where
        _fivetran_deleted = false
)

select *
from final

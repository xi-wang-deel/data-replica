-- vendor_invoices

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'vendor_bill_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        vendor_bill_id,
        vendor_payment_id,
        financial_transaction_id,
        deel_legal_entity_id,
        financial_account_id,
        beneficiary_vendor_bank_account_id,
        bill_netsuite_id,
        vendor_id,
        vendor_client_ref,

        -- Strings
        payment_route_type,
        match_case_description,
        bill_status,
        vendor_payment_status,
        legal_entity_country,
        legal_entity_name,
        financial_account_name,
        payment_type,
        bill_currency,
        payment_currency,
        vendor_currency,
        bill_reference,
        bill_memo,
        vendor_memo,
        vendor_company_name,
        vendor_status,
        vendor_country,
        vendor_bank_currency,
        vendor_bank_country,
        bill_amount_total_lc,
        bill_amount_total_usd,
        credit_amount_total_lc,
        credit_amount_total_usd,
        credit_amount_unapplied_total_lc,
        credit_amount_unapplied_total_usd,
        amount_total_from_bills_lc,
        amount_total_from_bills_usd,
        amount_total_from_credits_lc,
        amount_total_from_credits_usd,

        -- Booleans
        is_approved_bill,
        has_netsuite_bill,
        has_financial_transaction,
        is_synced_from_netsuite,
        has_payment_join,
        is_same_currency_bill_payment,
        is_same_currency_payment_vendor,
        is_same_country_le_vendor,
        is_same_country_le_vendor_bank,
        is_vendor_with_bank_details,

        -- Dates
        bill_due_date,
        bill_posting_period,

        -- Timestamps
        bill_issued_at,
        bill_created_at,
        vendor_authorized_at,
        vendor_created_at,
        vendor_updated_at,
        vendor_first_failed_at
        -- Semi-structured data

    from {{ ref('int_vendor_invoices') }}
)

select * from final

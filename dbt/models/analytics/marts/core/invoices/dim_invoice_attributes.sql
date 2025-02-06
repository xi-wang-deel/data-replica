-- dim_invoice_attributes.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        invoice_id,
        organization_id,
        contract_id,
        transformed_contract_oid,
        transformed_contractor_profile_id,
        transformed_client_profile_id,
        saas_fees_contract_id,

        -- Strings
        invoice_contract_type,
        internal_invoice_contract_type,
        final_invoice_contract_type,
        primary_product_code,
        product_category,
        invoice_category,
        payment_method_custom,
        invoice_pdf_document_label,

        -- Numerics
        pro_rata,
        pro_rata_percentage,
        early_payout_fee,
        client_balance_transactions_amount,

        -- Booleans
        is_eor_invoice,
        is_management_fee,
        is_alviere_transaction,
        is_first_time_parent_invoice_per_client,
        is_net_payment_terms,
        is_paid_with_correct_amount,
        is_perfectly_paid_parent_invoice,
        is_parent_invoice,

        -- Dates
        first_due_date,
        first_child_due_date,
        days_since_due_date,
        days_paid_before_due

        -- Timestamps

        -- Semi-structured data
    from {{ ref('int_invoice_attributes') }}
)

select *
from final

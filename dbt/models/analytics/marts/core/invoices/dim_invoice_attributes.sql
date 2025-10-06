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
        receivable_status,
        initial_receivable_status,
        po_number,
        gp_one_off_invoice_reason,
        billing_type,
        billing_service_cycle_identifier,
        billing_service_scope,
        payload_type,
        payload_action,
        failure_code,
        failure_description,
        product_categories,
        payout_status,
        invoice_categories,
        credit_balance_type,
        credit_source,

        -- Numerics
        pro_rata,
        pro_rata_percentage,
        early_payout_fee,
        client_balance_transactions_amount,
        management_fee_amount,
        prepaid_billing_credits_amount_usd,
        credits_amount_usd,
        invoice_credit_amount_dif,
        original_invoice_amount_usd,
        original_invoice_amount_lc,

        -- Booleans
        is_eor_invoice,
        is_management_fee,
        is_alviere_transaction,
        is_net_payment_terms,
        is_paid_with_correct_amount,
        is_perfectly_paid_parent_invoice,
        is_parent_invoice,
        is_one_off_invoice,
        is_gp_one_off_invoice,
        is_issued_via_billing_service,
        has_payment_adjustment,
        is_paid_on_time,
        is_ic_auto_approved,
        is_fully_paid_with_credits,
        is_partially_paid_with_credits,

        -- Dates
        days_since_due_date,
        days_paid_before_due,
        saas_fees_service_report_period,
        one_off_tool_invoice_service_period_date,
        days_received_before_estimated,

        -- Timestamps
        estimated_settlement_at

        -- Semi-structured data
    from {{ ref('int_invoice_attributes') }}
)

select *
from final

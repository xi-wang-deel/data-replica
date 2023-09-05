-- fact_invoices.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'invoices']
) }}

with final as (
    select
        i.invoice_id,
        i.admin_dash_link,
        i.contract_id,
        i.parent_invoice_id,
        i.is_parent_invoice,
        i.contractor_profile_id,
        i.client_profile_id,
        i.transaction_id,
        i.contractor_tx_id,
        i.team_id,
        i.organization_id,
        i.eor_team_id,
        i.payment_method_id,
        i.organization_payment_terms_id,
        i.reactivated_invoice_id,
        i.automation_rule_id,
        i.autopay_rule_id,
        i.invoice_oid,
        i.shield_msa_invoice_id,

        i.type,
        i.status,
        i.shield_shielded_status,
        i.amount,
        i.fx_rate,
        i.fx_rate_payment,
        i.amount_usd,
        i.payment_amount_usd,
        i.payment_amount,
        i.actual_amount_paid,
        i.currency,
        i.payment_currency,
        i.exchange_fee,
        i.fee,
        i.deel_fee,
        i.payment_method_fees,
        i.payment_method,
        i.external_transaction_id,
        i.approval_required_reason,
        i.issued_at,
        i.paid_at,
        i.is_paid,
        i.processed_at,
        i.released_by_date,
        i.beneficiary_details,
        i.money_received_at,
        i.payment_processed_at,

        i.period_end,
        i.period_start,
        i.is_early_paid,
        i.is_paid_to_contractor,
        i.adjustment,
        i.filename,
        i.ref,
        i.charge_back,
        i.terminate_contract_after_payment,
        i.description,
        i.cancellation_reason,
        i.cancelled_at,
        i.payment_fees,
        i.exchange_fees,
        i.currency_rates,
        i.fx_fees_params,
        i.created_at,
        i.updated_at,
        i.refund_for,
        i.is_full_refund,
        i.pro_rata,
        i.pro_rata_percentage,

        i.due_date,
        i.first_due_date,
        i.last_due_date,

        i.first_processing_at_status,
        i.netx_description,
        i.netx_type,
        i.netx_days_until_payment_due,
        i.netx_due_date,
        i.saas_fee_service_report_period,

        -- Custom fields
        i.saas_fees_contract_id,
        i.saas_fees_contract_type,
        i.initial_receivable_status,
        i.receivable_status,
        i.is_overdue,

        -- Finance fields
        i.early_payout_fee,
        i.early_payout_fee_usd,
        i.transformed_contract_oid,
        i.outstanding_balance_payment_id,
        i.transformed_contractor_profile_id,
        i.transformed_client_profile_id,
        i.tms_vs_invoice_lc_amount_delta,
        i.tms_vs_invoice_lc_amount_check_category,

        -- Deel Internal Fees aggregated by type
        i.total_saas_fee_local_currency,
        i.total_custom_domain_fee_local_currency,
        i.total_equipment_fee_local_currency,
        i.total_dpa_fee_local_currency,
        i.total_outstanding_balance_local_currency,
        i.total_deel_premium_fee_local_currency,
        i.total_contractor_services_local_currency,
        i.total_deel_fees_local_currency,
        i.total_saas_fee_usd,
        i.total_custom_domain_fee_usd,
        i.total_equipment_fee_usd,
        i.total_dpa_fee_usd,
        i.total_outstanding_balance_usd,
        i.total_deel_premium_fee_usd,
        i.total_deel_fees_usd,
        i.total_contractor_services_usd,

        -- Invoice flags
        i.is_eor_invoice,
        i.is_first_time_parent_invoice_per_client,
        i.was_ever_first_time_parent_invoice_per_client

    from
        {{ ref('base_invoices') }} i
)

select *
from final

-- test_fact_invoice_payment_statements

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
) }}

with payment_statements as (
    select *
    from {{ ref('test_int_payment_statements') }}
),

final as (
    select
        -- IDs
        invoice_id,
        contract_id,
        contractor_profile_id,
        profile_id,
        root_invoice_id,
        transaction_id,
        contractor_tx_id,
        organization_id,
        team_id,
        eor_team_id,
        payment_method_id,
        organization_payment_terms_id,
        reactivated_invoice_id,
        automation_rule_id,
        autopay_rule_id,
        invoice_oid,
        autopilot_root_invoice_id,
        recipient_legal_entity_id,
        moved_to_processing_by_user_id,
        sender_legal_entity_id,
        proof_of_payment_file_id,
        shield_msa_invoice_id,
        external_transaction_id,
        refund_for,
        -- Strings
        contract_type,
        contract_type_group,
        contract_type_main,
        source_of_revenue,
        skipped_reason,
        credit_reason,
        type,
        status,
        shield_shielded_status,
        reconciliation_status,
        currency,
        payment_currency,
        payment_method,
        approval_required_reason,
        filename,
        ref,
        description,
        admin_dash_link,
        cancellation_reason,
        payment_method_type,
        -- Numerics
        shield_exchange_fee,
        sub_total,
        total_tax,
        amount,
        payment_amount,
        fx_exchange_fee_local_currency,
        conversion_rate,
        payment_conversion_rate,
        amount_usd,
        payment_amount_usd,
        fx_exchange_fee_usd,
        reconciled_amount,
        actual_amount_paid,
        exchange_fee,
        fee,
        deel_fee,
        adjustment,
        fee_credit_applied,
        provider_variable,
        -- Booleans
        is_parent_invoice,
        preserve,
        is_auto,
        skip_releasing_balance,
        is_sealed,
        shield_is_prepared,
        sharing_enabled,
        can_release_funds,
        is_organization_payment,
        is_paid,
        is_early_paid,
        is_paid_to_contractor,
        is_written_off,
        terminate_contract_after_payment,
        is_payable_off_platform,
        _fivetran_deleted,
        -- Dates
        released_by_date,
        period_end,
        period_start,
        -- Timestamps
        due_date,
        issued_at,
        paid_at,
        money_received_at,
        payment_processed_at,
        processed_at,
        charge_back,
        cancelled_at,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced,
        -- Semi-structured data
        user_rates,
        payment_method_fees,
        beneficiary_details,
        currency_rates,
        payment_fees,
        exchange_fees,
        fx_fees_params
    from payment_statements
)

select *
from final

-- fintech_credit_notes.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with final as (
    select
        ---IDs
        invoice_id,
        contractor_profile_id,
        profile_id,
        parent_invoice_id,
        transaction_id,
        contractor_tx_id,
        organization_id,
        team_id,
        eor_team_id,
        invoice_oid,
        recipient_legal_entity_id,
        sender_legal_entity_id,
        refund_for,

        --Strings
        contract_type,
        contract_type_group,
        contract_type_main,
        source_of_revenue,
        credit_reason,
        type,
        refund_for_type,
        status,
        shield_shielded_status,
        reconciliation_status,
        refund_for_status,
        currency,
        payment_currency,
        refund_for_currency,
        description,
        admin_dash_link,
        domain,
        invoice_pdf_document_label,
        cn_child_type,

        --Numerics
        shield_exchange_fee,
        sub_total,
        total_tax,
        amount,
        payment_amount,
        refund_for_amount,
        fx_exchange_fee_local_currency,
        conversion_rate,
        payment_conversion_rate,
        amount_usd,
        payment_amount_usd,
        invoice_local_currency_rate,
        invoice_payment_local_currency_rate,
        fx_exchange_fee_usd,
        reconciled_amount,
        exchange_fee,
        fee,
        deel_fee,
        adjustment,
        fee_credit_applied,

        -- Booleans
        is_parent_invoice,
        preserve,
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
        is_currency_consistent,
        is_child_credit_note_amount_consistent,
        is_child_credit_note_amount_consistent_usd,
        has_amount_consistent_only_lc,
        is_credit_note_without_parent,
        is_parent_ok,

        -- Timestamps
        issued_at,
        paid_at,
        created_at,
        updated_at,
        refund_for_issued_at,
        _fivetran_synced,

        -- Semi-structured data
        user_rates,
        beneficiary_details,
        currency_rates,
        exchange_fees

    from {{ ref('int_fintech_credit_notes') }}
)

select *
from final

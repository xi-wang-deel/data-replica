-- stg_deel_public__invoice.sql

{{
  config(
    materialized = 'table',
    unique_key = 'invoice_id',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as invoice_id,
        contract_id,
        contractor_id as contractor_profile_id,
        user_id as profile_id,

        root_invoice_id,
        internal_tx_id as transaction_id,
        contractor_tx_id,
        organization_id,
        team_id,
        eor_team_id,
        payment_method_id,
        organization_payment_terms_id,

        reactivated_id as reactivated_invoice_id,
        automation_rule_id,
        autopay_rule_id,
        invoice_id as invoice_oid,
        autopilot_root_invoice_id,
        recipient_legal_entity_id,
        moved_to_processing_by_user_id,
        sender_legal_entity_id,
        proof_of_payment_file_id,
        shield_msa_invoice_id,

        user_rates,
        coalesce(contract_id in (-200, -223, -218), false) as is_parent_invoice,
        preserve,
        source_of_revenue,
        is_auto,
        skip_releasing_balance,
        is_sealed,
        shield_is_prepared,
        sharing_enabled,
        shield_exchange_fee,
        can_release_funds,
        skipped_reason,
        credit_reason,
        is_organization_payment,
        sub_total,
        total_tax,

        type,
        status,
        shield_shielded_status,
        amount,
        payment_amount,
        actual_amount_paid,
        currency,
        payment_currency,
        exchange_fee,
        fee,
        deel_fee,
        payment_method_fees,
        payment_method,
        tx_id as external_transaction_id,
        approval_required_reason,
        refund_for,

        due_date,
        issued_at,
        paid_at,
        (
            status in ('paid', 'processing')
            and (paid_at is not null or processed_at is not null)
        ) as is_paid, -- single field for PAID invoice logic
        released_by_date,
        beneficiary_details,
        money_received_at,
        period_end,
        period_start,
        payment_processed_at,
        processed_at,

        is_early_paid,
        is_paid_to_contractor,
        coalesce(is_written_off, false) as is_written_off,
        adjustment,
        filename,
        ref,

        charge_back,
        terminate_contract_after_payment,
        description,
        cancellation_reason,
        cancelled_at,

        rates as currency_rates,
        payment_fees as payment_fees,
        exchange_fees as exchange_fees,
        fx_fees_params,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'invoice') }}
    where
        true
        and deleted_at is null
        and _fivetran_deleted = false
        and {{ filter_out_test_profile_id('contractor_id') }}
        and {{ filter_out_test_profile_id('user_id') }}
        and {{ filter_out_test_contract_id('contract_id') }}
        and {{ filter_out_test_team_id('team_id') }}
        and {{ filter_out_test_org_id('organization_id') }}
)

select *
from final

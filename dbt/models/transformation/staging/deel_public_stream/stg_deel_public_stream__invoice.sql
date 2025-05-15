-- stg_deel_public_stream__invoice

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as invoice_id,

        -- IDs
        sender_legal_entity_id,
        proof_of_payment_file_id,
        moved_to_processing_by_user_id,
        tx_id,
        organization_payment_terms_id,
        payment_method_id,
        eor_team_id,
        is_individually_shown_fee,
        is_paid_to_contractor,
        contractor_id,
        user_id,
        contract_id,
        internal_tx_id,
        organization_id,
        reactivated_id,
        autopay_rule_id,
        original_invoice_id,
        automation_rule_id,
        contractor_tx_id,
        is_early_paid,
        root_invoice_id,
        team_id,
        invoice_id as invoice_public_id,
        actual_amount_paid,
        recipient_legal_entity_id,
        shield_msa_invoice_id,
        paid_before_due_by,

        -- Strings
        ref,
        skipped_reason,
        source,
        status,
        source_of_revenue,
        shield_shielded_status,
        approval_required_reason,
        "_meta/op" as meta_op,
        immutability_hash,
        cancellation_reason,
        payment_currency,
        currency,
        reconciliation_status,
        credit_reason,
        filename,
        description,
        type,
        {{ payment_method_mapping('payment_method') }} as payment_method_type,
        domain,
        beneficiary_details['provider']::text as beneficiary_provider,

        -- Numerics
        shield_exchange_fee,
        refund_for,
        reconciled_amount,
        fee_credit_applied,
        amount,
        payment_amount,
        adjustment,
        payment_balance_amount,
        payment_amount_due,
        sub_total,
        amount_refunded,
        deel_fee,
        total_tax,
        exchange_fee,
        fee,
        coalesce(
            try_cast(payment_method_fees['fixed']::text as numeric(38, 8)),
            try_cast(
                get_path(
                    parse_json(payment_fees),
                    concat(payment_method, '.', currency, '.paymentMethodFees.fixed')
                )::string as number
            )
        ) as provider_fixed,
        coalesce(
            try_cast(payment_method_fees['variable']::text as numeric(38, 8)),
            try_cast(
                get_path(
                    parse_json(payment_fees),
                    concat(payment_method, '.', currency, '.paymentMethodFees.variable')
                )::string as number
            )
        ) as provider_variable,
        case
            when exchange_fees[payment_currency] = 'NaN' then null
            else round(exchange_fees[payment_currency]::float, 2)
        end as fx_exchange_fee_local_currency,
        rates['rates'][currency]::float as invoice_local_currency_rate,
        rates['rates'][payment_currency]::float as invoice_payment_local_currency_rate,
        rates['risks'][currency]::numeric(38, 8) as invoice_fx_risks,
        rates['risk']::numeric(38, 8) as invoice_fx_risk,

        -- Booleans
        coalesce(contract_id in (-200, -223, -218), false) as is_parent_invoice,
        is_sealed,
        after_payment_actions_processed,
        skip_releasing_balance,
        is_payable_off_platform,
        is_organization_payment,
        terminate_contract_after_payment,
        shield_is_prepared,
        is_written_off,
        sharing_enabled,
        can_release_funds,
        is_net_x,
        preserve,
        (
            status in ('paid', 'processing')
            and (paid_at is not null or processed_at is not null)
        ) as is_paid,

        -- Dates
        -- Timestamps
        paid_at,

            -- Semi-structured data
        pdf_data,
        extra_data,
        payment_fees,
        beneficiary_details,
        rates as currency_rates,
        user_rates,
        exchange_fees,
        line_item_rates,
        fx_fees_params,

        payment_method_fees,

        -- Other
        charge_back,
        archived_at,
        payment_processed_at,
        due_date,
        cancelled_at,
        flow_published_at,
        created_at,
        period_start,
        money_received_at,
        processed_at,
        deleted_at,
        locked_for_payment_at,
        issued_at,
        released_by_date,
        period_end,
        updated_at

    from {{ source('deel_public_stream', 'invoice') }}
    where meta_op != 'd'
)

select *
from final

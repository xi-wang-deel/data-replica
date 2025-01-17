-- stg_deel_public__invoice.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'invoice_id',
    snowflake_warehouse = 'TRANSFORMING_S',
    incremental_strategy = 'merge',
    schema = 'deel_public',
    on_schema_change = 'append_new_columns',
    tags = ['hourly', 'invoice_full_refresh'],
    post_hook = ['delete from {{this}} where deleted_at is not null or _fivetran_deleted = true'],
  )
}}

{%- if is_incremental() -%}
    {%- set date_query -%}
        select max(_fivetran_synced) from {{ this }}
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set max_date = date_result.columns[0].values()[0] -%}

        {{ log("Max Date: " ~ max_date, True) }} -- noqa
    {% endif %}
{% endif %}

{% set pull_payment_methods = (
    'stripe_ach',
    'stripe_card',
    'stripe_sepa_debit',
    'brex',
    'go_cardless',
    'stripe_bacs_debit',
    'go_cardless_becs',
    'client_balance',
    'internal',
    'fee_credits',
    'bt_card',
    'adyen_card',
    'alviere_ach',
    'ach',
    'eor_funding_balance'
) %}

{% set push_payment_methods = (
    'bank_transfer',
    'transferwise',
    'mercury_wire',
    'coinbase',
    'pay_pal',
    'bt_pay_pal'
) %}

with final as (
    select
        -- IDs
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
        tx_id as external_transaction_id,
        refund_for,

        -- Strings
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
        cancellation_reason,
        case
            when payment_method in {{ pull_payment_methods }} then 'pull'
            when payment_method in {{ push_payment_methods }} then 'push'
        end as payment_method_type,
        domain,
        -- Numerics
        shield_exchange_fee,
        sub_total,
        total_tax,
        amount,
        payment_amount,
        reconciled_amount,
        actual_amount_paid,
        exchange_fee,
        fee,
        deel_fee,
        adjustment,
        fee_credit_applied,
        -- In Jun23, dev started to populate provider fixed and variables in payment_fees column by a product bug
        -- Adding this coalesce to check first payment_method_fees which is the main source and payment_fees if no results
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
        preserve,
        is_auto,
        skip_releasing_balance,
        is_sealed,
        shield_is_prepared,
        sharing_enabled,
        can_release_funds,
        is_organization_payment,
        (
            status in ('paid', 'processing')
            and (paid_at is not null or processed_at is not null)
        ) as is_paid, -- single field for PAID invoice logic
        is_early_paid,
        is_paid_to_contractor,
        coalesce(is_written_off, false) as is_written_off,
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
        rates as currency_rates,
        payment_fees,
        exchange_fees,
        fx_fees_params
    from {{ source('deel_public', 'invoice') }}
    where
        true
        {% if is_incremental() %}
        and _fivetran_synced >= '{{ max_date }}' -- noqa
        {% endif %}
        and {{ filter_out_test_profile_id('contractor_id') }}
        and {{ filter_out_test_profile_id('user_id') }}
        and {{ filter_out_test_contract_id('contract_id') }}
        and {{ filter_out_test_team_id('team_id') }}
        and {{ filter_out_test_org_id('organization_id') }}
)

select *
from final

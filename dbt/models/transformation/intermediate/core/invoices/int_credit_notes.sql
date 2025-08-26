-- int_credit_notes.sql

{{
  config(
    materialized = 'table',
    unique_key = 'invoice_id',
    schema = 'core',
    snowflake_warehouse = 'TRANSFORMING_S',
    tags = ['hourly']
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

-- imports credit notes or credit statements which by definition is identified by type = ('CREDIT_NOTE', 'CREDIT_STATEMENT')
credit_notes as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
),

refund_statements as (
    select
        invoice_id,
        team_id,
        organization_id
    from {{ ref('stg_deel_public__invoice') }}
    where contract_id in (-218)
),

base_team as (
    select
        team_id,
        organization_id
    from {{ ref('base_team') }}
    where team_id is not null
),

-- sequencing books data for constructing document label id string
most_recent_sequencing_books as (
    select
        invoice_id,
        max(sequencing_book_index) as max_sequencing_book_index,
        max_by(year, sequencing_book_index) as max_year,
        max_by(output_prefix, sequencing_book_index) as max_output_prefix,
        max_output_prefix || '-' || max_year || '-' || max_sequencing_book_index as invoice_pdf_document_label
    from {{ ref('stg_deel_public__sequencing_books') }}
    where output_prefix = 'CN'
    group by 1
),

final as (
    select
        -- IDs
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.profile_id,
        i.root_invoice_id as parent_invoice_id,
        i.transaction_id,
        i.contractor_tx_id,
        coalesce(i.organization_id, rs.organization_id, t1.organization_id) as organization_id,
        i.team_id,
        i.eor_team_id,
        i.payment_method_id,
        i.organization_payment_terms_id,
        i.reactivated_invoice_id,
        i.automation_rule_id,
        i.autopay_rule_id,
        i.invoice_oid,
        i.autopilot_root_invoice_id,
        i.recipient_legal_entity_id,
        i.moved_to_processing_by_user_id,
        i.sender_legal_entity_id,
        i.proof_of_payment_file_id,
        i.shield_msa_invoice_id,
        i.external_transaction_id,
        i.refund_for,
        -- Strings
        c.contract_type,
        c.contract_type_group,
        c.contract_type_main,
        i.source_of_revenue,
        i.skipped_reason,
        i.credit_reason,
        i.type,
        i.status,
        i.shield_shielded_status,
        i.reconciliation_status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        i.approval_required_reason,
        i.filename,
        i.ref,
        i.description,
        'https://admin.deel.network/invoices/single/' || i.invoice_id as admin_dash_link,
        i.cancellation_reason,
        i.payment_method_type,
        i.domain,
        books.invoice_pdf_document_label,
        -- Numerics
        i.shield_exchange_fee,
        i.sub_total,
        i.total_tax,
        i.amount,
        i.payment_amount,
        i.invoice_local_currency_rate,
        i.invoice_payment_local_currency_rate,
        i.fx_exchange_fee_local_currency,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.invoice_local_currency_rate, fx.fx_rate)) as conversion_rate,
        iff(i.payment_currency in ('USD', 'USDC'), 1, coalesce(i.invoice_payment_local_currency_rate, fx2.fx_rate))
            as payment_conversion_rate,
        round(i.amount / conversion_rate, 2) as amount_usd,
        i.payment_amount / payment_conversion_rate as payment_amount_usd,
        round(i.fx_exchange_fee_local_currency / conversion_rate, 2) as fx_exchange_fee_usd,
        i.reconciled_amount,
        i.actual_amount_paid,
        i.exchange_fee,
        i.fee,
        i.deel_fee,
        i.adjustment,
        i.fee_credit_applied,
        round(i.fee_credit_applied / conversion_rate, 2) as fee_credit_applied_usd,
        i.provider_variable,
        i.invoice_fx_risks,
        i.invoice_fx_risk,
        -- Booleans
        i.is_parent_invoice,
        i.preserve,
        i.is_auto,
        i.skip_releasing_balance,
        i.is_sealed,
        i.shield_is_prepared,
        i.sharing_enabled,
        i.can_release_funds,
        i.is_organization_payment,
        i.is_paid,
        i.is_early_paid,
        i.is_paid_to_contractor,
        i.is_written_off,
        i.terminate_contract_after_payment,
        i.is_payable_off_platform,
        i._fivetran_deleted,
        -- Dates
        i.released_by_date,
        i.period_end,
        i.period_start,
        -- Timestamps
        i.due_date,
        i.issued_at,
        i.paid_at,
        i.money_received_at,
        i.payment_processed_at,
        i.processed_at,
        i.charge_back,
        i.cancelled_at,
        i.created_at,
        i.updated_at,
        i.deleted_at,
        i._fivetran_synced,
        -- Semi-structured data
        i.user_rates,
        i.payment_method_fees,
        i.beneficiary_details,
        i.currency_rates,
        i.payment_fees,
        i.exchange_fees,
        i.fx_fees_params
    from credit_notes as i
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
        left join conversion as fx
            on
                i.currency = fx.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx.conversion_date
        left join conversion as fx2
            on
                i.payment_currency = fx2.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx2.conversion_date
        left join base_team as t1
            on i.team_id = t1.team_id
        left join refund_statements as rs
            on
                parent_invoice_id = rs.invoice_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
)

select *
from final

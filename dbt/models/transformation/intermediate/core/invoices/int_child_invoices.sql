-- int_child_invoices.sql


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

-- imports child invoices which by definition excludes payment statements (contracts -223 & -200), refund statements (contract -218), and is not a credit note or credit statement (as filtered by type)
child_invoices as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where
        type not in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
        and contract_id not in (-223, -200, -218)
),

-- this will be used to coalesce the organization id of the child invoices using the parent's org id, like we used to do in base invoices
payment_statements as (
    select
        invoice_id,
        team_id,
        organization_id,
        organization_payment_terms_id,
        due_date

    from {{ ref('stg_deel_public__invoice') }}
    where
        contract_id in (-223, -200)
),

auto_billing_payment_attempts as (
    select distinct payment_statement_id
    from {{ ref('stg_deel_client_payments__auto_billing_configuration_payment_attempts') }}
    where success = true
),

base_team as (
    select
        team_id,
        organization_id
    from {{ ref('base_team') }}
    where team_id is not null
),

overdue_invoices_history as (
    select
        invoice_id,
        created_at
    from {{ ref('stg_deel_credit_control__cached_overdue_invoices') }}
    -- Qualify is required to select the last record for the date because in source table we have snapshot for each 10 minutes
    qualify row_number() over (partition by invoice_id order by created_at desc) = 1
),

overdue_invoices as (
    select distinct
        overdue.invoice_id,
        iff(overdue.created_at::date = current_date and child_invoices.status != 'paid', true, false) as is_overdue
    from overdue_invoices_history as overdue
        inner join child_invoices
            on overdue.invoice_id = child_invoices.invoice_id
),

refunds as (
    select
        i.root_invoice_id,
        i.refund_for,
        i.invoice_id,
        i.amount,
        i.payment_amount,
        i.issued_at::date as issued_date,
        iff(i.currency in ('USD', 'USDC'), 1, coalesce(i.invoice_local_currency_rate, fx.fx_rate)) as conversion_rate,
        round(i.amount / conversion_rate, 2) as refund_amount_usd
    from {{ ref('stg_deel_public__invoice') }} as i
        left join conversion as fx
            on
                i.currency = fx.to_currency
                and coalesce(i.paid_at, i.updated_at)::date = fx.conversion_date
    where i.type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
),

refund_aggregations as (
    select
        child_invoices.invoice_id,
        count(distinct refunds.invoice_id) as num_refunds_issued,
        sum(refunds.amount) as refund_amount_lc,
        sum(refunds.refund_amount_usd) as total_refunded_amount_usd,
        min(refunds.issued_date) as first_refund_issued_date,
        max(refunds.issued_date) as last_refund_issued_date

    from refunds
        left join child_invoices
            on refunds.refund_for = child_invoices.invoice_id
    where child_invoices.invoice_id is not null
    group by all
),

one_off_invoice as (
    select
        invoice_id,
        due,
        type
    from {{ ref('stg_deel_public__off_cycles') }}
),

netx_payment_terms as (
    select
        id as organization_payment_terms_id,
        description as netx_description,
        type as netx_type,
        days_until_payment_due as netx_days_until_payment_due,
        dbt_valid_to
    from {{ ref('deel_public__organization_payment_terms_snapshot') }}
    where
        type != 'NA'
        and dbt_valid_to is null
),

netx_payment_statements as (
    select
        ps.invoice_id,
        ps.organization_payment_terms_id,
        pt.netx_description,
        pt.netx_type,
        pt.netx_days_until_payment_due,
        pt.dbt_valid_to,
        ps.due_date
    from payment_statements as ps
        left join netx_payment_terms as pt
            on ps.organization_payment_terms_id = pt.organization_payment_terms_id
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
    where output_prefix = 'INV'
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
        coalesce(i.organization_id, t1.organization_id) as organization_id,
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
        i.beneficiary_provider,
        case
            when ooi.type = 'NORMAL' then 'one_off'
            when ooi.type = 'NO_INVOICE' then 'internal_data'
            else 'cycle'
        end as admin_invoice_cycle_type,
        iff(i.due_date::date <= '2024-12-18', netx.netx_description, npt.netx_description)
            as netx_description,
        iff(i.due_date::date <= '2024-12-18', netx.netx_type, npt.netx_type)
            as netx_type,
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
        round(i.fx_exchange_fee_local_currency / payment_conversion_rate, 2) as fx_exchange_fee_usd,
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
        refunds.num_refunds_issued,
        refunds.total_refunded_amount_usd,
        refunds.refund_amount_lc,
        iff(i.due_date::date <= '2024-12-18', netx.netx_days_until_payment_due, npt.netx_days_until_payment_due)
            as netx_days_until_payment_due,
        -- Booleans
        i.is_parent_invoice,
        coalesce(od.is_overdue, false) as is_overdue,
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
        autobilling.payment_statement_id is not null as is_paid_with_auto_billing,
        iff(is_paid_with_auto_billing = true and i.payment_method_type = 'pull', true, false) as is_paid_with_autopay,
        -- Dates
        i.released_by_date,
        i.period_end,
        i.period_start,
        -- Timestamps
        refunds.first_refund_issued_date,
        refunds.last_refund_issued_date,
        iff(i.due_date::date <= '2024-12-18', dateadd('day', coalesce(netx.netx_days_until_payment_due, 0), i.due_date), i.due_date)
            as due_date,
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
    from child_invoices as i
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
        left join overdue_invoices as od
            on i.invoice_id = od.invoice_id
        left join refund_aggregations as refunds
            on i.invoice_id = refunds.invoice_id
        left join one_off_invoice as ooi
            on i.invoice_id = ooi.invoice_id
        left join netx_payment_statements as netx
            on parent_invoice_id = netx.invoice_id
        left join netx_payment_terms as npt
            on i.organization_payment_terms_id = npt.organization_payment_terms_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
        left join auto_billing_payment_attempts as autobilling
            on parent_invoice_id = autobilling.payment_statement_id

)

select *
from final

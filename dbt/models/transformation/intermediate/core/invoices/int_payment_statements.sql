-- int_payment_statements.sql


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

-- imports payment statements which by definition is identified by contract_id = -223 and -200
payment_statements as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where contract_id in (-223, -200)
),

base_team as (
    select
        team_id,
        organization_id
    from {{ ref('base_team') }}
    where team_id is not null
),

credit_notes as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where type in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
),

child_invoices as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where
        type not in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
        and contract_id not in (-223, -200, -218)
),

refund_statements as (
    select *
    from {{ ref('stg_deel_public__invoice') }}
    where contract_id in (-218)
),

refunds as (
    select
        payment_statements.invoice_id as ps_invoice_id,
        refund_statements.invoice_id as rs_invoice_id,
        refund_statements.amount,
        refund_statements.issued_at,
        iff(refund_statements.currency in ('USD', 'USDC'), 1, coalesce(refund_statements.invoice_local_currency_rate, fx.fx_rate)) as conversion_rate,
        round(refund_statements.amount / conversion_rate, 2) as refund_amount_usd
    from refund_statements
        inner join credit_notes
            on refund_statements.invoice_id = credit_notes.root_invoice_id
        left join child_invoices
            on credit_notes.refund_for = child_invoices.invoice_id
        left join payment_statements
            on child_invoices.root_invoice_id = payment_statements.invoice_id
        left join conversion as fx
            on
                refund_statements.currency = fx.to_currency
                and coalesce(refund_statements.paid_at, refund_statements.updated_at)::date = fx.conversion_date
),

refund_aggregations as (
    select
        refunds.ps_invoice_id as invoice_id,
        count(distinct refunds.rs_invoice_id) as num_refunds_issued,
        sum(refunds.amount) as refund_amount_lc,
        sum(refunds.refund_amount_usd) as total_refunded_amount_usd,
        min(refunds.issued_at) as first_refund_issued_date,
        max(refunds.issued_at) as last_refund_issued_date

    from refunds
    group by all

),

due_dates as (
    select
        root_invoice_id as parent_invoice_id,
        min(due_date) as due_date
    from child_invoices
    where type != 'PAYMENT_PROCESSING_FEE'
    group by all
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

child_netx as (
    select
        netx.*,
        ci.root_invoice_id as parent_invoice_id
    from child_invoices as ci
        inner join netx_payment_terms as netx
            on ci.organization_payment_terms_id = netx.organization_payment_terms_id
    where
        ci.issued_at::date >= '2024-12-19'
        and ci.type != 'PAYMENT_PROCESSING_FEE'

    -- choose one child invoice as they all have identical payment_terms_id
    qualify row_number() over (partition by parent_invoice_id order by netx.dbt_valid_to desc) = 1
),

-- sequencing books data for constructing document label id string
most_recent_sequencing_books as (
    select
        invoice_id,
        sequencing_book_index as max_sequencing_book_index,
        year as max_year,
        output_prefix as max_output_prefix,
        output_prefix || '-' || max_year || '-' || max_sequencing_book_index as invoice_pdf_document_label
    from {{ ref('stg_deel_public__sequencing_books') }}
    where output_prefix in ('REC', 'PQ')
    -- payment statements have prefix REC or PQ (output REC or S), if REC exists we display that one, if not if falls back to S
    -- as explained here https://letsdeel.slack.com/archives/C06MC3R17MW/p1741105184847119?thread_ts=1739966513.653979&cid=C06MC3R17MW
    qualify row_number() over (partition by invoice_id order by output_prefix) = 1
),

auto_billing_payment_attempts as (
    select distinct payment_statement_id
    from {{ ref('stg_deel_client_payments__auto_billing_configuration_payment_attempts') }}
    where success = true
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
        iff(i.issued_at::date >= '2024-12-19', child_netx.netx_description, netx.netx_description)
            as netx_description,
        iff(i.issued_at::date >= '2024-12-19', child_netx.netx_type, netx.netx_type)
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
        ra.num_refunds_issued,
        ra.total_refunded_amount_usd,
        ra.refund_amount_lc,
        iff(i.issued_at::date >= '2024-12-19', child_netx.netx_days_until_payment_due, netx.netx_days_until_payment_due)
            as netx_days_until_payment_due,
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
        auto_billing_payment_attempts.payment_statement_id is not null as is_paid_with_auto_billing,
        -- Dates
        i.released_by_date,
        i.period_end,
        i.period_start,
        -- Timestamps
        ra.first_refund_issued_date,
        ra.last_refund_issued_date,
        case
            -- PS has netX terms included in due_date prior to netX update
            when i.issued_at::date <= '2024-12-18' and i.organization_payment_terms_id is not null then i.due_date
            -- When PS has no netX payment terms (prior to netX update), we take the min child due_date
            when i.issued_at::date <= '2024-12-18' and i.organization_payment_terms_id is null then dd.due_date
            -- After netX update to child invoices, PS due_date is not filled, and thus we take child_invoice due_date
            when i.issued_at::date >= '2024-12-19' then dd.due_date end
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
    from payment_statements as i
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
        left join refund_aggregations as ra
            on i.invoice_id = ra.invoice_id
        left join due_dates as dd
            on i.invoice_id = dd.parent_invoice_id
        left join netx_payment_terms as netx
            on i.organization_payment_terms_id = netx.organization_payment_terms_id
        left join child_netx
            on i.invoice_id = child_netx.parent_invoice_id
        left join most_recent_sequencing_books as books
            on i.invoice_id = books.invoice_id
        left join auto_billing_payment_attempts
            on i.invoice_id = auto_billing_payment_attempts.payment_statement_id
)

select *
from final

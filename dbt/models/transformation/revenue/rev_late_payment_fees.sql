--rev_late_payment_fees.sql
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

service_reports as (
    select
        servicereports_id as report_id,
        invoice_id,
        amount as late_payment_fee
    from {{ ref('stg_deel_public__service_reports') }}
    where
        type in ('finance_late_payment_fee')
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

invoices as (
    select
        invoice_id,
        invoice_oid,
        root_invoice_id,
        description as invoice_description,
        transaction_id,
        profile_id,
        organization_id,
        paid_at,
        updated_at,
        team_id,
        issued_at,
        status,
        currency
    from {{ ref('stg_deel_public__invoice') }}
    where
        contract_id in (-233, -242)
        and type not in ('EOR_DEPOSIT', 'CREDIT_NOTE', 'REFUND_STATEMENT')
        and status in ('pending', 'processing', 'paid', 'open')
),

late_payment_fee as (
    select
        service_reports.report_id,
        invoices.transaction_id as transaction_id,
        invoices.invoice_id,
        invoices.invoice_oid,
        invoices.root_invoice_id,
        invoices.invoice_description,
        null as contract_id, --late payment invoices it's not attached to a contract
        null as contract_oid, --late payment invoices it's not attached to a contract
        null as contract_type, --late payment invoices it's not attached to a contract
        invoices.profile_id,
        invoices.team_id,
        invoices.organization_id,
        invoices.paid_at,
        invoices.issued_at,
        invoices.status,
        invoices.currency,
        c.fx_rate,
        service_reports.late_payment_fee
    from
        service_reports
        inner join invoices
            on service_reports.invoice_id = invoices.invoice_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on invoices.team_id = teams.team_id
        left join conversion as c
            on
                invoices.currency = c.to_currency
                and coalesce(invoices.paid_at, invoices.updated_at)::date = c.conversion_date
),

final as (
    select
        lpf.report_id,
        lpf.transaction_id,
        lpf.invoice_id,
        lpf.invoice_oid,
        lpf.root_invoice_id,
        lpf.contract_id,
        lpf.contract_type,
        lpf.contract_oid,
        lpf.invoice_description,
        lpf.profile_id,
        lpf.team_id,
        lpf.organization_id,
        lpf.paid_at,
        lpf.issued_at,
        lpf.status,
        lpf.currency,
        'late_payment_fee' as type,
        lpf.late_payment_fee,
        lpf.fx_rate,
        lpf.late_payment_fee / coalesce(lpf.fx_rate, 0) as late_payment_fee_usd
    from
        late_payment_fee as lpf
)

select *
from final

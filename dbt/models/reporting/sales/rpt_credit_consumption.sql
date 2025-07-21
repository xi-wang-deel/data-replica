-- rpt_credit_consumption.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with prepaid_billing_client_contracts as (
    select * from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
    where status != 'CANCELLED'
),

prepaid_billing_invoices_year_dates as (
    select * from {{ ref('rpt_prepaid_billing_invoices_year_dates') }}
),

fee_balance_transactions_with_invoice_type as (
    -- simplify transactions to invoice and type grain
    select
        organization_id,
        invoice_id,
        type,
        sum(amount) as amount,
        min(created_at) as created_at
    from {{ ref('stg_deel_public__fee_balance_transactions') }}
    where canceled_at is null
    group by all
),

fee_balance_transactions as (
    -- simplify transactions to invoice grain
    select
        organization_id,
        invoice_id,
        sum(amount) as amount,
        min(created_at) as created_at
    from fee_balance_transactions_with_invoice_type
    group by all
),

credit_windows_base as (
    select
        i.organization_id,
        i.invoice_id,
        i.order_form_year_start_date as credit_valid_from,
        i.order_form_year_end_date as credit_valid_to,
        coalesce(pc.has_credit_rollover, oc.has_credit_rollover, false) as has_credit_rollover,
        coalesce(pc.credit_rollover_percent, oc.credit_rollover_percent, 0) as credit_rollover_percent,
        coalesce(bt.amount, 0) as balance_transaction_amount -- actual funding of DBCs based on change in fee balance transactions from paying prepaid billing invoices
    from prepaid_billing_invoices_year_dates as i
        left join prepaid_billing_client_contracts as oc
            on i.original_prepaid_billing_client_contract_id = oc.prepaid_billing_client_contract_id
        left join prepaid_billing_client_contracts as pc
            on i.parent_prepaid_billing_client_contract_id = pc.prepaid_billing_client_contract_id
        left join fee_balance_transactions as bt
            on i.invoice_id = bt.invoice_id
),

credit_windows as (
    -- aggregate windows to credit_valid_to dates only
    select
        organization_id,
        credit_valid_to,
        boolor_agg(has_credit_rollover) as has_credit_rollover,
        max(credit_rollover_percent) as credit_rollover_percent,
        sum(balance_transaction_amount) as total_balance_transaction_amount,
        sum(total_balance_transaction_amount) over (partition by organization_id order by credit_valid_to) as consumption_threshold -- up to and including credit_valid_to, what is the cumulative expected consumption
    from credit_windows_base
    group by all
),

calc_consumption as (
    -- add consumption
    select
        {{ dbt_utils.generate_surrogate_key(['cw.organization_id', 'cw.credit_valid_to']) }} as unique_key,
        cw.organization_id,
        cw.credit_valid_to as prepaid_credit_valid_to,

        coalesce(cw.total_balance_transaction_amount, 0) as paid_prepaid_credits_in_period,
        coalesce(-sum(bt.amount), 0) as fee_consumption_to_date,
        fee_consumption_to_date
        - lag(fee_consumption_to_date, 1, 0) over (partition by cw.organization_id order by cw.credit_valid_to) as fee_consumption_in_period,

        cw.consumption_threshold,
        cw.consumption_threshold - fee_consumption_to_date as consumption_delta,

        boolor_agg(cw.has_credit_rollover) as has_credit_rollover,
        max(cw.credit_rollover_percent) as credit_rollover_percent

    from credit_windows as cw
        left join fee_balance_transactions_with_invoice_type as bt
            on
                cw.credit_valid_to::date >= bt.created_at::date
                and cw.organization_id = bt.organization_id
                and bt.type in ('PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_REFUND', 'DEEL_CREDIT_SPENDING')
                and bt.amount < 0
    group by all
),

calc_credit_rollover as (
    select
        *,

        case
            when
                has_credit_rollover
                then paid_prepaid_credits_in_period * credit_rollover_percent
            else 0
        end as max_credit_rollover_amount,

        case
            when consumption_delta > 0 then least(max_credit_rollover_amount, consumption_delta)
            else 0
        end as elected_to_rollover,

        sum(elected_to_rollover)
            over (partition by organization_id order by prepaid_credit_valid_to)
            as elected_to_rollover_to_date,

        row_number() over (partition by organization_id order by prepaid_credit_valid_to) as expiry_order_number

    from calc_consumption
)

select *
from calc_credit_rollover

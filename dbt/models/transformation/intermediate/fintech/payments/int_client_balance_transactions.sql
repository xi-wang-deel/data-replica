-- int_client_balance_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'client_balance_transaction_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with client_balance_transactions as (
    select
        client_balance_transaction_id,
        organization_id,
        item_id,

        client_balance_transaction_oid,
        idempotency_key,
        currency,
        type,

        amount,
        available_at,
        created_at,
        cancelled_at

    from {{ ref('stg_deel_public__client_balance_transactions') }}
    -- this org is currently not included in test orgs because it's missing creator id field, so we add it manually
    where
        organization_id != 6810
        and {{ filter_out_test_org_id('organization_id') }}
),

int_credit_notes as (
    select *
    from {{ ref('int_credit_notes') }}
),

int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

payments_transaction_from_client_balance as (/* payments allocation from client balance */
    select distinct
        pta.invoice_id as client_balance_transaction_id,
        pta.payments_transaction_id,
        pta.invoice_id is not null as is_client_balance_transaction

    from {{ ref('stg_deel_client_payments__payments_transaction_allocations') }} as pta
    where
        pta.resource_type = 'CLIENT_BALANCE'
    qualify (row_number() over (partition by client_balance_transaction_id order by pta.payments_transaction_id)) = 1
),

notional_interest_daily_rates as (
    select
        date,
        currency,
        credit_base_rate::float as notional_credit_base_rate,
        debit_base_rate::float as notional_debit_base_rate,
        max(date) over (partition by currency) = date as is_last_rate
    from {{ ref('stg_api__notional_interest_rates') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

final as (
    select
        -- IDs
        cbt.client_balance_transaction_id,
        cbt.organization_id,
        cbt.item_id,
        case
            /*
                The client_balance_transactions table defines the client balance transactions for overpayments as "OVERPAYMENT"
                In the finance layer, these need to be reclassified as BALANCE_TRANSFER to maintain internal consistency across all payment statements within our finance data models
                The adjusted fields will resolve the inconsistencies between the definitions.
                - 'BALANCE_TRANSFER' use the payment_transaction_id as the item_id
                - 'REFUND' use the refund_statement as the item_id
            */
            when pcb.is_client_balance_transaction and cbt.type = 'OVERPAYMENT' then pcb.payments_transaction_id
            when cbt.type = 'REFUND' then coalesce(cn.parent_invoice_id, cbt.item_id)
            else cbt.item_id
        end as adjusted_item_id,
        pcb.payments_transaction_id,
        -- Strings
        cbt.client_balance_transaction_oid,
        cbt.idempotency_key,
        cbt.currency,
        cbt.type,
        case
            when pcb.is_client_balance_transaction and cbt.type = 'OVERPAYMENT' then 'BALANCE_TRANSFER'
            when cbt.type = 'MANUAL_ADJUSTMENT' and ci.type = 'EOR_FUNDING_STATEMENT' then 'EOR_FUNDING_TO_GB_TRANSFER' /* Manual adjustments where money from EOR funds were moved to the client general balance*/
            when
                cbt.idempotency_key like '%FutureEORBalance%' and cbt.type in ('EOR_FUNDING_PAY_OUT', 'EOR_FUNDING_PAY_IN')
                then concat(cbt.type, '_NETTING')
            else cbt.type
        end as adjusted_type,
        -- Numerics
        cbt.amount,
        div0null(cbt.amount, c.fx_rate) as amount_usd,
        coalesce(nidr.notional_credit_base_rate, nidrm.notional_credit_base_rate) / 100 as notional_credit_base_rate,
        coalesce(nidr.notional_debit_base_rate, nidrm.notional_debit_base_rate) / 100 as notional_debit_base_rate,

        -- Booleans

        -- Dates

        -- Timestamps
        cbt.available_at,
        cbt.created_at,
        cbt.cancelled_at

        -- Semi-structured data
    from client_balance_transactions as cbt
        left join payments_transaction_from_client_balance as pcb
            on cbt.client_balance_transaction_id = pcb.client_balance_transaction_id
        left join conversion as c
            on
                cbt.created_at::date = c.conversion_date
                and cbt.currency = c.to_currency
        left join notional_interest_daily_rates as nidr
            on
                cbt.currency = nidr.currency
                and cbt.created_at::date = nidr.date
        left join notional_interest_daily_rates as nidrm
            on
                cbt.currency = nidrm.currency
                and cbt.created_at::date > nidrm.date
                and nidrm.is_last_rate = true
        left join int_credit_notes as cn
            on
                cbt.item_id = cn.invoice_id
                and cbt.type = 'REFUND'
        left join int_child_invoices as ci
            on
                cbt.item_id = ci.invoice_id
                and cbt.type = 'MANUAL_ADJUSTMENT'
)

select * from final

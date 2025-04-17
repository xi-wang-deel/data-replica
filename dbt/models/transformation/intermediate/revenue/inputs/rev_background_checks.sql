-- rev_background_checks.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with conversion as (--CTE for getting the fx rate daily by currency
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

invoice as (--handling small transformation to get contract_oid by description and filtering just the needed invoices
    select
        invoice_id,
        parent_invoice_id,
        nullif(split_part(description, 'for contract ', 2), '') as description_contract_oid_v1,
        nullif(split_part(description, ' | ', 3), '') as description_contract_oid_v2,
        nullif(split_part(description, ' | ', 2), '') as description_contract_oid_v3,
        coalesce(description_contract_oid_v1, description_contract_oid_v2, description_contract_oid_v3) as description_contract_oid,
        description,
        profile_id,
        organization_id,
        issued_at,
        status,
        currency_rates,
        status as invoice_status,
        payment_method,
        coalesce(paid_at, money_received_at)::date as paid_date
    from {{ ref('int_child_invoices') }}
    where
        (
            is_paid = true
            or (
                status = 'processing'
                and paid_at is not null
            )
            or (processed_at is not null)
        )
        and contract_id in (-230, -243, -233)
        and type in ('PAYMENT', 'BACKGROUND_CHECK_FEE_ONE_OFF')
        and status not in ('refunded', 'credited')
),

invoice_contracts as (--joining together invoices + contracts to complement data we don't have in the source
    select
        invoice.invoice_id,
        invoice.parent_invoice_id,
        invoice.description_contract_oid,
        contract.contract_id,
        invoice.description,
        invoice.profile_id,
        invoice.organization_id,
        invoice.issued_at,
        invoice.status,
        invoice.currency_rates,
        invoice.invoice_status,
        invoice.payment_method,
        invoice.paid_date
    from invoice
        left join {{ ref('stg_deel_public__contract') }} as contract
            on contract.contract_oid = invoice.description_contract_oid
),

transactions as (--getting the transactions needed for this revenue stream
    select
        transaction_id,
        team_id,
        currency,
        currency_fx_rate,
        invoice_id,
        --here we are using pay out transactions, so in the source the amounts will always be negative
        --we are using the abs() function so we can have the as absolute to proper recognize as revenue
        abs(amount) as absolute_transaction_amount_local_currency
    from {{ ref('int_transactions') }}
    where
        transaction_type = 'pay_out'
        and absolute_transaction_amount_local_currency > 0
),

final as (--final model joining CTEs together
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tr.transaction_id', 'i.invoice_id', 'i.contract_id']) }} as unique_key,
        null as line_item_id,
        tr.transaction_id,
        i.invoice_id,
        i.contract_id,
        i.organization_id,
        44 as revenue_stream_id,

        -- Strings
        tr.currency,
        null as line_item_type,
        i.invoice_status,
        i.payment_method,

        -- Numbers
        coalesce(tr.currency_fx_rate, fxt.fx_rate_from_forex) as fx_rate,
        tr.absolute_transaction_amount_local_currency as amount_in_local_currency,
        tr.absolute_transaction_amount_local_currency / fx_rate as revenue_in_usd,

        -- Timestamps
        i.paid_date as revenue_date,
        i.paid_date as sales_revenue_date
    from
        transactions as tr
        inner join invoice_contracts as i
            on tr.invoice_id = i.invoice_id
        left join conversion as fxt
            on
                tr.currency = fxt.to_currency
                and i.paid_date = fxt.conversion_date
)

select * from final

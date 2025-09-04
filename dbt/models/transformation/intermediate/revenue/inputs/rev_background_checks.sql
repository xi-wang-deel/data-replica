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
        issued_at::date as issued_date,
        issued_at,
        status,
        transaction_id,
        conversion_rate,
        currency,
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
        invoice.currency,
        invoice.conversion_rate,
        invoice.transaction_id,
        invoice.organization_id,
        invoice.issued_date,
        invoice.issued_at,
        invoice.status,
        invoice.currency_rates,
        invoice.invoice_status,
        invoice.payment_method,
        invoice.paid_date
    from invoice
        left join {{ ref('stg_deel_public__contract') }} as contract
            on invoice.description_contract_oid = contract.contract_oid
),

service_reports as (
    select
        invoice_id,
        servicereports_id as report_id,
        amount as sr_amount
    from {{ ref('stg_deel_public__service_reports') }}
    where type in ('background_check')
),

final as (--final model joining CTEs together
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['sr.report_id', 'i.invoice_id', 'i.contract_id']) }} as unique_key,
        null as line_item_id,
        sr.report_id,
        i.transaction_id,
        i.invoice_id,
        i.contract_id,
        i.organization_id,
        44 as revenue_stream_id,

        -- Strings
        i.currency,
        null as line_item_type,
        i.invoice_status,
        i.payment_method,

        -- Numbers
        coalesce(i.conversion_rate, fxt.fx_rate_from_forex) as fx_rate,
        sr.sr_amount as amount_in_local_currency,
        sr.sr_amount / fx_rate as revenue_in_usd,

        -- Timestamps
        i.issued_date as revenue_date,
        i.issued_at as revenue_date_ts,
        i.paid_date as sales_revenue_date
    from
        service_reports as sr
        inner join invoice_contracts as i
            on sr.invoice_id = i.invoice_id
        left join conversion as fxt
            on
                i.currency = fxt.to_currency
                and i.paid_date = fxt.conversion_date
)

select * from final

-- rev_payins.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 16
with conversion as (
    --Bring forex to transform revenue to USD
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

transactions as (
    --Bring transactions data to enrich the data available
    select
        transaction_id,
        team_id,
        created_at,
        profile_id,
        abs(amount) as amount,
        currency
    from {{ ref('int_transactions') }}
),

fx_spread_invoices as (
    --Here we bring the source of FX Payin spread revenues coming directly from payment statements/parent invoices
    select
        invoice_id,
        invoice_oid,
        transaction_id,
        team_id,
        organization_id,
        paid_at,
        paid_at::date as paid_date,
        issued_at::date as issued_date,
        issued_at,
        payment_currency as currency,
        exchange_fee,
        currency_rates,
        created_at,
        status as invoice_status,
        payment_method,
        provider_fixed,
        provider_variable
    from {{ ref('stg_deel_public__invoice') }}
    --For rules of recognition, we use paid invoices or invoices in status processing or refunded where we have a paid_at filled
    --We are recognizing refunded because we keep the fx revenues and just refund the original amount of the invoice to the client
    where
        (
            is_paid = true
            or (
                invoice_status in ('processing')
                and paid_at is not null
            )
            or (processed_at is not null)

            or (
                invoice_status in ('paid')
                and type = 'REFUND_STATEMENT'
            )
        )
        and root_invoice_id is null
        and status not in ('cancelled', 'failed')
),

invoice_base as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes'),
        ref('int_payment_statements'),
        ref('int_refund_statements')
    ]) }}
),

contract_attribution as (
    --Once the source of fx revenues is the payment statements/parent invoices and by standard they don't have the attribution by contract_id
    --We use this CTE to calculate the % attribution between the invoices that contributes to the Payin Spread.
    select
        parent_invoice_id,
        contract_id,
        sum(amount_usd) as root_and_contract_total,
        sum(root_and_contract_total) over (partition by parent_invoice_id) as root_total,
        div0null(root_and_contract_total, root_total) as perc_attribution
    from invoice_base

    where
        --The invoices that contributes to the Payin Spread is when the payment currency is different from the invoice currency
        payment_currency != currency
        and parent_invoice_id is not null
        and contract_id > 0
        and (
            is_paid = true
            or (
                status in ('processing', 'refunded')
                and paid_at is not null
            )
            or (processed_at is not null)
            or (
                status in ('paid')
                and type = 'REFUND_STATEMENT'
            )
        )
        and status not in ('cancelled', 'failed')
    group by 1, 2
),

spread as (
    select
        --Join together the transactions, fx spread invoices, contract attributions and forex conversion
        tr.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        tr.created_at,
        tr.profile_id,
        coalesce(tr.team_id, inv.team_id) as team_id,
        inv.organization_id,
        inv.paid_at::date as paid_date,
        inv.paid_at,
        inv.issued_at,
        inv.currency,
        tr.amount,
        inv.exchange_fee,
        coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate,
        c.fx_rate_from_forex,
        inv.currency_rates['risks'][inv.currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        coalesce(att.perc_attribution, 1) as perc_attribution,
        att.contract_id,
        inv.invoice_status,
        inv.issued_date,
        inv.payment_method,
        inv.provider_fixed,
        inv.provider_variable
    from
        transactions as tr
        left join fx_spread_invoices as inv
            on tr.transaction_id = inv.transaction_id
        left join contract_attribution as att
            on inv.invoice_id = att.parent_invoice_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and inv.paid_date = c.conversion_date
    where inv.organization_id not in (3536, 18019, 24217) --removing deel orgs, we don't charge employees for payin spread
),

unioned as (
    select
        -- IDs
        null as line_item_id,
        transaction_id,
        invoice_id,
        contract_id,
        organization_id,
        16 as revenue_stream_id,
        profile_id,

        -- Strings
        currency,
        null as line_item_type,
        invoice_status,
        payment_method,

        -- Numbers
        fx_rate,
        exchange_fee * perc_attribution as amount_in_local_currency,
        amount_in_local_currency / fx_rate as revenue_in_usd,

        -- Timestamps
        coalesce(paid_date, issued_date) as revenue_date,
        coalesce(paid_at, issued_at) as revenue_date_ts,
        coalesce(paid_date, issued_date) as sales_revenue_date
        --Refunds won't have paid_at, so we recognize using issued at
    from spread
    where
        exchange_fee > 0

    union all

    select
        -- IDs
        null as line_item_id,
        transaction_id,
        invoice_id,
        contract_id,
        organization_id,
        18 as revenue_stream_id,
        profile_id,

        -- Strings
        currency,
        null as line_item_type,
        invoice_status,
        payment_method,

        -- Numbers
        fx_rate,
        provider_fixed * perc_attribution as amount_in_local_currency,
        amount_in_local_currency / fx_rate as revenue_in_usd,

        -- Timestamps
        coalesce(paid_date, issued_date) as revenue_date,
        coalesce(paid_at, issued_at) as revenue_date_ts,
        coalesce(paid_date, issued_date) as sales_revenue_date
        --Refunds won't have paid_at, so we recognize using issued at
    from spread
    where
        provider_fixed > 0

    union all

    select
        -- IDs
        null as line_item_id,
        transaction_id,
        invoice_id,
        contract_id,
        organization_id,
        19 as revenue_stream_id,
        profile_id,

        -- Strings
        currency,
        null as line_item_type,
        invoice_status,
        payment_method,

        -- Numbers
        fx_rate,
        provider_variable * perc_attribution as amount_in_local_currency,
        amount_in_local_currency / fx_rate as revenue_in_usd,

        -- Timestamps
        coalesce(paid_date, issued_date) as revenue_date,
        coalesce(paid_at, issued_at) as revenue_date_ts,
        coalesce(paid_date, issued_date) as sales_revenue_date
        --Refunds won't have paid_at, so we recognize using issued at
    from spread
    where
        provider_variable > 0

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'invoice_id', 'contract_id', 'revenue_stream_id']) }} as unique_key,
        *
    from unioned
)

select * from final

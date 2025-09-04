-- rev_saas_fees_and_premium.sql


{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

base_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes'),
    ])}}
),

invoices as (
    select
        i.transaction_id,
        i.invoice_id,
        i.organization_id,
        i.team_id,
        i.contract_id,
        atts.transformed_contract_oid,
        atts.saas_fees_contract_id,
        i.currency,
        i.type,
        i.status,
        i.payment_method,
        i.amount,
        i.conversion_rate as fx_rate,
        i.is_paid,
        i.paid_at,
        i.issued_at,
    from base_invoices as i
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
),

service_reports as (
    select
        invoice_id,
        sum(amount) as sr_amount
    from {{ ref('stg_deel_public__service_reports')}}
    where type in ('saas_per_contract', 'discount')
    --the discount will be negative amounts, so we will report just the magamement fee - discounts
        and created_at >= '2025-01-01'
        --period when the prepaid payments started, so we need to rely on service reports for revenue reporting
    group by all
),

fees as (
    select
        {{ dbt_utils.generate_surrogate_key(['fees.transaction_id', 'fees.invoice_id', 'fees.saas_fees_contract_id']) }} as unique_key,
        fees.transaction_id,
        fees.invoice_id,
        cont.contract_id,
        fees.organization_id,
        fees.status as invoice_status,
        fees.paid_at::date as paid_date,
        fees.issued_at::date as issued_date,
        fees.issued_at,
        fees.currency,
        iff(cont.contract_id is not null, shd.contract_id is not null, te.is_deel_shield) as is_deel_shield,
        iff(fees.contract_id = -221, true, false) as is_deel_premium,
        iff(fees.currency not like 'USD%' and fees.fx_rate = 1, c.fx_rate_from_forex, fees.fx_rate) as fx_rate,
        fees.payment_method,
        coalesce(sr_amount, fees.amount) as amount,
        coalesce(sr_amount, fees.amount) / iff(fees.currency not like 'USD%' and fees.fx_rate = 1, c.fx_rate_from_forex, fees.fx_rate) as amount_usd
    from
        invoices as fees
        left join conversion as c
            on
                fees.currency = c.to_currency
                and fees.paid_at::date = c.conversion_date
        left join {{ ref('stg_deel_public__teams') }} as te
            on fees.team_id = te.team_id
        left join {{ ref('stg_deel_public__contract') }} as cont
            on fees.transformed_contract_oid = cont.contract_oid
        left join {{ ref('stg_deel_public__shield_contracts') }} as shd
            on cont.contract_id = shd.contract_id
        left join service_reports as sr
            on sr.invoice_id = fees.invoice_id
    where
        (
            (invoice_status = 'processing' and fees.paid_at is not null)
            or fees.is_paid = true
        )
        and fees.contract_id in (-207, -208, -221, -232, -233)
        and fees.type in ('PAYMENT', 'MISSING_SAAS_FEE', 'STANDALONE_SAAS_FEE')
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'invoice_id', 'contract_id']) }} as unique_key,
        null as line_item_id,
        transaction_id,
        invoice_id,
        contract_id,
        organization_id,
        case
            when is_deel_shield = true then 5
            when is_deel_premium = true then 34
            else 28
        end as revenue_stream_id,

        -- Strings
        currency,
        null as line_item_type,
        invoice_status,
        payment_method,

        -- Numbers
        fx_rate,
        amount as amount_in_local_currency,
        amount_usd as revenue_in_usd,

        -- Timestamps
        issued_date as revenue_date,
        issued_at as revenue_date_ts,
        paid_date as sales_revenue_date

    from fees

)

select *
from final

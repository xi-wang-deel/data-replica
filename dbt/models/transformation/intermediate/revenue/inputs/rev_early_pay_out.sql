-- rev_early_pay_out

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 8
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

invoice_base as (
    select *
    from {{ ref('int_child_invoices') }}

    union all

    select *
    from {{ ref('int_credit_notes') }}

    union all

    select *
    from {{ ref('int_payment_statements') }}

    union all

    select *
    from {{ ref('int_refund_statements') }}
),

org_map as (
    select
        date,
        contractor_profile_id,
        contract_id,
        organization_id,
        count(*) over (partition by contractor_profile_id, date) as org_count
    from {{ ref('temp_contract_profile_org_mapping') }}
    group by 1, 2, 3, 4
),

transactions as (
    select
        transaction_id,
        created_at::date as created_date,
        invoice_id,
        profile_id,
        used_psp as payment_method,
        contract_id,
        currency,
        abs(amount) as amount

    from {{ ref('int_transactions') }}
    where
        contract_id = -204
        and transaction_type = 'pay_out'
),

invoices as (
    select
        organization_id,
        invoice_id,
        status as invoice_status,
        payment_method,
        conversion_rate as fx_rate
    from invoice_base
    where status not in ('failed')
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tr.transaction_id', 'tr.invoice_id', 'om.contract_id']) }} as unique_key,
        null as line_item_id,
        tr.transaction_id,
        tr.invoice_id,
        om.contract_id,
        inv.organization_id,
        8 as revenue_stream_id,

        -- Strings
        tr.currency,
        null as line_item_type,
        inv.invoice_status,
        inv.payment_method,

        -- Numbers
        coalesce(inv.fx_rate, c.fx_rate_from_forex) as fx_rate,
        div0null(tr.amount, coalesce(om.org_count, 1)) as amount_in_local_currency,
        amount_in_local_currency / fx_rate as revenue_in_usd,

        -- Timestamps
        tr.created_date as revenue_date,
        tr.created_date as sales_revenue_date

    from
        transactions as tr
        inner join invoices as inv
            on tr.invoice_id = inv.invoice_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and tr.created_date = c.conversion_date
        left join org_map as om
            on
                tr.created_date = om.date::date
                and tr.profile_id = om.contractor_profile_id
)

select *
from final

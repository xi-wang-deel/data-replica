-- int_sales_invoice_settlement.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with invoices as (
    select *
    from {{ ref('int_child_invoices') }}

    union all

    select *
    from {{ ref('int_payment_statements') }}
),

final as (
    select
        invoice_id,
        contract_id,
        status,
        type,
        paid_at,
        issued_at,
        money_received_at,
        amount_usd,
        datediff(hour, paid_at, money_received_at) as time_to_pay_hours,
        coalesce(time_to_pay_hours <= 48, false) as is_paid_within_48_hours,
        iff(money_received_at is not null, true, false) as is_payment_settled
    from invoices
    where
        status not in ('failed', 'refunded')
        and issued_at <= current_date
)

select * from final

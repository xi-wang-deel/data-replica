-- int_sales_invoice_settlement.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements')
    ]) }}
),

final as (
    select
        invoice_id,
        contract_id,
        organization_id,
        status,
        type,
        paid_at,
        issued_at,
        money_received_at,
        amount_usd,
        datediff(hour, paid_at, money_received_at) as time_to_pay_hours,
        datediff(hour, paid_at, current_date()) as time_from_initiated_to_current,

        coalesce(time_to_pay_hours <= 240, false) as is_paid_within_x_hours,
        coalesce(time_from_initiated_to_current <= 240, false) as is_within_payment_window,

        iff(money_received_at is not null, true, false) as is_payment_settled
    from invoices
    where
        status not in ('failed', 'refunded', 'credited')
        and issued_at <= current_date
)

select * from final

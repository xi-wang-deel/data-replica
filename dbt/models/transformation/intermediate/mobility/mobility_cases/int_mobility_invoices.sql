-- int_mobility_invoices

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'process_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['payment_plan_id']) }} as unique_key,
        process_id,
        process_quote_id as quote_id,
        invoice_id,
        amount as total_invoice_amount_usd,
        invoice_paid_at as invoice_paid_date,
        payment_status
    from {{ ref('int_mobility_payment_plans') }}

    union all
    select
        {{ dbt_utils.generate_surrogate_key(['quote_id']) }} as unique_key,
        process_id,
        quote_id,
        invoice_id,
        invoice_amount_usd as total_invoice_amount_usd,
        paid_at as invoice_paid_date,
        status
    from {{ ref('int_mobility_process_quotes') }}
)

select * from final

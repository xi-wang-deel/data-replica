-- fact_mobility_payment_plans

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'payment_plan_id',
    tags = ['hourly', 'mobility']
  )
}}

with number_splits as (
    select
        process_quote_id,
        max(split) as quote_splits
    from {{ ref('stg_deel_mobility__payment_plans') }}
    group by 1
),

final as (
    select
        payment_plans.payment_plan_id,
        payment_plans.process_quote_id,
        payment_plans.invoice_id,
        payment_plans.invoice_public_id,
        payment_plans.payment_status,
        payment_plans.split,
        payment_plans.amount,
        payment_plans.percentage,
        number_splits.quote_splits,
        inv.paid_at as invoice_paid_at,
        inv.due_date as invoice_due_date,
        inv.is_overdue as is_invoice_overdue,
        payment_plans.processed_at,
        payment_plans.created_at,
        payment_plans.updated_at
    from
        {{ ref('stg_deel_mobility__payment_plans') }} as payment_plans
        left join {{ ref('base_invoices') }} as inv
            on payment_plans.invoice_id = inv.invoice_id
        left join number_splits
            on payment_plans.process_quote_id = number_splits.process_quote_id
)

select *
from final

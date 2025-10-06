-- int_mobility_payment_plans

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'payment_plan_id',
    tags = ['hourly', 'mobility']
  )
}}

with payment_plans as (
    select * from {{ ref('stg_deel_mobility__payment_plans') }}
),

number_splits as (
    select
        process_quote_id,
        max(split) as quote_splits
    from payment_plans
    group by 1
),

invoices as (
    select
        invoice_id,
        paid_at as invoice_paid_at,
        due_date as invoice_due_date,
        case
            when (
                status = 'processing'
                or (
                    status = 'pending'
                    and shield_shielded_status = 'processing'
                )
            )
            and contract_id > 0
            and amount > 0
                then 'processing'
            when
                status = 'pending'
                and shield_shielded_status = 'pending'
                and contract_id > 0
                and amount > 0
                and (
                    current_timestamp() <= due_date
                    or due_date is null
                )
                then 'pending'
            -- overdue if pending and past due date
            when
                status = 'pending'
                and shield_shielded_status = 'pending'
                and contract_id > 0
                and amount > 0
                and current_timestamp() > due_date then 'overdue'
        end as initial_receivable_status,
        case
            when contract_type in ('shield_msa', 'gp_client_agreement') and initial_receivable_status in ('pending', 'overdue') then null
            when contract_type = 'gp_client_agreement' and initial_receivable_status = 'processing' then null
            else initial_receivable_status
        end as receivable_status,
        iff(receivable_status = 'overdue', true, false) as is_invoice_overdue
    from {{ ref('int_child_invoices') }}
),

final as (
    select
        payment_plans.payment_plan_id,
        payment_plans.process_quote_id,
        quotes.process_id,
        payment_plans.invoice_id,
        payment_plans.invoice_public_id,
        payment_plans.payment_status,
        payment_plans.split,
        payment_plans.amount,
        payment_plans.percentage,
        number_splits.quote_splits,
        inv.invoice_paid_at,
        inv.invoice_due_date,
        inv.is_invoice_overdue,
        payment_plans.processed_at,
        payment_plans.created_at,
        payment_plans.updated_at
    from payment_plans
        left join invoices as inv
            on payment_plans.invoice_id = inv.invoice_id
        left join number_splits
            on payment_plans.process_quote_id = number_splits.process_quote_id

        left join {{ ref('stg_deel_mobility__process_quotes') }} as quotes
            on payment_plans.process_quote_id = quotes.quote_id
)

select * from final

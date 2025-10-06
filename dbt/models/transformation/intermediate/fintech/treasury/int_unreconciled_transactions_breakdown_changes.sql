-- int_unreconciled_transactions_breakdown_changes

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['daily']
) }}

with base_snapshot as (
    select *
    from {{ ref('int_unreconciled_transactions_breakdown_snapshot') }}
),

dates as (
    select date
    from {{ ref('int_date') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['s.organization_id', 'coalesce(d.date, current_date())']) }} as unique_key,
        s.organization_id,
        coalesce(d.date, current_date()) as date,
        s.has_paygroup_tag,
        s.n_transactions,
        s.transactions_amount_usd,
        s.amount_allocated_to_ps_usd,
        s.amount_allocated_to_balance_usd,
        s.amount_refunded_usd,
        s.not_fully_allocated_amount_to_ps_usd,
        s.not_fully_allocated_amount_usd,
        s.not_fully_allocated_transactions,
        s.amount_to_be_allocated_usd,
        s.payment_transaction_delta,
        s.payment_transaction_delta_perc_over_total_transactions_amount,
        s.not_fully_reconciled_payment_statements,
        s.unallocated_amount_usd,
        s.payment_adjustment_amount_usd,
        s.payment_amount_due_usd,
        s.payment_amount_usd,
        s.delta,
        s.delta_perc_over_payment_due_amount
    from base_snapshot as s
        left join dates as d
            on
                date_trunc('day', s.dbt_valid_from) <= d.date
                and coalesce(date_trunc('day', s.dbt_valid_to), current_date()) > d.date
)

select *
from final
qualify row_number() over (partition by unique_key order by date desc) = 1 -- temp hotifx

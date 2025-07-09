-- int_unreconciled_transactions_breakdown

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['daily']
) }}


-- we want to aggregate the models that feed this one on an org level, since they have different granularities

with client_payment_statements_breakdown as (
    select
        organization_id,
        has_paygroup_tag,
        count(distinct iff(is_ps_not_fully_reconciled, payment_statement_id, null)) as not_fully_reconciled_payment_statements,
        sum(unallocated_amount_usd) as unallocated_amount_usd,
        sum(payment_adjustment_amount_usd) as payment_adjustment_amount_usd,
        sum(payment_amount_due_usd) as payment_amount_due_usd,
        sum(payment_amount_usd) as payment_amount_usd
    from {{ ref('int_client_payment_statements_breakdown') }}
    group by all
),

payment_transactions_breakdown as (
    select
        organization_id,
        has_paygroup_tag,
        count(distinct payment_transaction_id) as n_transactions,
        sum(transactions_amount_usd) as transactions_amount_usd,
        sum(amount_allocated_to_ps_usd) as amount_allocated_to_ps_usd,
        sum(amount_allocated_to_balance_usd) as amount_allocated_to_balance_usd,
        sum(amount_refunded_usd) as amount_refunded_usd,
        sum(not_fully_allocated_amount_to_ps_usd) as not_fully_allocated_amount_to_ps_usd,
        sum(not_fully_allocated_amount_usd) as not_fully_allocated_amount_usd,
        count(distinct iff(is_not_fully_allocated = true, payment_transaction_id, null)) as not_fully_allocated_transactions,
        sum(not_fully_allocated_amount_usd - not_fully_allocated_amount_to_ps_usd) as amount_to_be_allocated_usd,
        sum(delta) as delta,
        div0(sum(delta), sum(transactions_amount_usd)) as delta_perc_over_total_transactions_amount
    from {{ ref('int_payment_transactions_breakdown') }}
    group by all
),

-- we need to aggregate these at the payment transaction id level, because we can have one pt id
-- with multiple invoices. If we don't aggregate, the join will explode the amounts in base_deel_payments__payment_transactions

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ptb.organization_id', 'ptb.has_paygroup_tag']) }} as unique_key,
        ptb.organization_id,
        ptb.has_paygroup_tag,
        ptb.n_transactions,
        ptb.transactions_amount_usd,
        ptb.amount_allocated_to_ps_usd,
        ptb.amount_allocated_to_balance_usd,
        ptb.amount_refunded_usd,
        ptb.not_fully_allocated_amount_to_ps_usd,
        ptb.not_fully_allocated_amount_usd,
        ptb.not_fully_allocated_transactions,
        ptb.amount_to_be_allocated_usd,
        ptb.delta,
        ptb.delta_perc_over_total_transactions_amount,
        cptb.not_fully_reconciled_payment_statements,
        cptb.unallocated_amount_usd,
        cptb.payment_adjustment_amount_usd,
        cptb.payment_amount_due_usd,
        cptb.payment_amount_usd

    from payment_transactions_breakdown as ptb
        left join client_payment_statements_breakdown as cptb
            on
                ptb.organization_id = cptb.organization_id
                and ptb.has_paygroup_tag = cptb.has_paygroup_tag
)

select *
from final

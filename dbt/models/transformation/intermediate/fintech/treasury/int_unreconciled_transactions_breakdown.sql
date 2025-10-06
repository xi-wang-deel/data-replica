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
    -- filters from looker https://deel.cloud.looker.com/merge?mid=Ju0OgliIbrLrRfTNw4hraF
    where
        date_part('year', created_at) = 2024
        and payment_currency not in ('COP', 'MXN')
        and is_org_to_be_allocated_since_2024 = true
        and payment_method in ('bank_transfer', 'mercury_wire', 'transferwise', 'coinbase')
        and status in ('paid', 'processing')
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
        sum(
            transactions_amount_usd
            - amount_allocated_to_ps_usd
            - amount_allocated_to_balance_usd
            - amount_refunded_usd
            - (not_fully_allocated_amount_usd - not_fully_allocated_amount_to_ps_usd)
        ) as payment_transaction_delta

    from {{ ref('int_payment_transactions_breakdown') }}
    -- filters from this looker https://deel.cloud.looker.com/merge?mid=GjKJ29giXTlhvlAAFP6huh
    where
        date_part('year', created_at) = 2024
        and currency not in ('COP', 'MXN')
        and is_org_to_be_allocated_since_2024 = true
        and has_paygroup_tag = false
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
        ptb.transactions_amount_usd::numeric(38, 2) as transactions_amount_usd,
        ptb.amount_allocated_to_ps_usd::numeric(38, 2) as amount_allocated_to_ps_usd,
        ptb.amount_allocated_to_balance_usd::numeric(38, 2) as amount_allocated_to_balance_usd,
        ptb.amount_refunded_usd::numeric(38, 2) as amount_refunded_usd,
        ptb.not_fully_allocated_amount_to_ps_usd::numeric(38, 2) as not_fully_allocated_amount_to_ps_usd,
        ptb.not_fully_allocated_amount_usd::numeric(38, 2) as not_fully_allocated_amount_usd,
        ptb.not_fully_allocated_transactions,
        ptb.amount_to_be_allocated_usd::numeric(38, 2) as amount_to_be_allocated_usd,
        ptb.payment_transaction_delta::numeric(38, 2) as payment_transaction_delta,
        (ptb.payment_transaction_delta / ptb.transactions_amount_usd)::numeric(38, 2)
            as payment_transaction_delta_perc_over_total_transactions_amount,
        cptb.not_fully_reconciled_payment_statements,
        cptb.unallocated_amount_usd::numeric(38, 2) as unallocated_amount_usd,
        cptb.payment_adjustment_amount_usd::numeric(38, 2) as payment_adjustment_amount_usd,
        cptb.payment_amount_due_usd::numeric(38, 2) as payment_amount_due_usd,
        cptb.payment_amount_usd::numeric(38, 2) as payment_amount_usd,
        (
            ptb.transactions_amount_usd
            - cptb.payment_amount_due_usd
            - cptb.payment_adjustment_amount_usd
            - ptb.amount_allocated_to_balance_usd
            - ptb.amount_refunded_usd
        )::numeric(38, 2
        ) as delta,
        ((div0(delta, cptb.payment_amount_due_usd)) * 100)::numeric(38, 2) as delta_perc_over_payment_due_amount

    from payment_transactions_breakdown as ptb
        left join client_payment_statements_breakdown as cptb
            on
                ptb.organization_id = cptb.organization_id
                and ptb.has_paygroup_tag = cptb.has_paygroup_tag
)

select *
from final

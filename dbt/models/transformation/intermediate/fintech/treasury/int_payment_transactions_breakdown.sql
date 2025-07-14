-- int_payment_transactions_breakdown

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['daily']
) }}

with pti as (
    select
        *,
        coalesce(
            allocation_status = 'PARTIALLY_ALLOCATED' or allocation_status = 'UNALLOCATED' or allocation_status is null,
            false
        ) as is_not_fully_allocated
    from {{ ref('stg_deel_admin__payments_transaction_info') }}
),

-- we need to aggregate these at the payment transaction id level, because we can have one pt id
-- with multiple invoices. If we don't aggregate, the join will explode the amounts in base_deel_payments__payment_transactions

aggregated_allocations as (
    select
        pta.payments_transaction_id,
        array_agg(pta.invoice_id) as invoices_in_payment_transaction,
        sum(coalesce(pta.amount_allocated_to_ps_usd, 0)) as amount_allocated_to_ps_usd,
        sum(coalesce(pta.amount_allocated_to_balance_usd, 0)) as amount_allocated_to_balance_usd,
        sum(coalesce(pta.amount_refunded_usd, 0)) as amount_refunded_usd,
        sum(iff(pti.is_not_fully_allocated = true, coalesce(pta.amount_allocated_to_ps_usd, 0), 0)) as not_fully_allocated_amount_to_ps_usd
    from {{ ref('int_payments_transaction_allocations') }} as pta
        left join pti
            on pta.payments_transaction_id = pti.payments_transaction_id
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['org.organization_id', 'org.has_paygroup_tag', 'bpt.payment_transaction_id']) }} as unique_key,
        org.organization_id,
        org.has_paygroup_tag,
        bpt.is_org_to_be_allocated_since_2024,
        bpt.payment_transaction_id,
        bpt.created_at,
        bpt.currency,
        pta.invoices_in_payment_transaction,
        pti.is_not_fully_allocated,
        -- count(distinct bpt.payment_transaction_id) as n_transactions,
        round(coalesce(div0(bpt.amount, bpt.fixerio_rate), 0), 2) as transactions_amount_usd,
        round(coalesce(pta.amount_allocated_to_ps_usd, 0), 2) as amount_allocated_to_ps_usd,
        round(coalesce(pta.amount_allocated_to_balance_usd, 0), 2) as amount_allocated_to_balance_usd,
        round(coalesce(pta.amount_refunded_usd, 0), 2) as amount_refunded_usd,
        round(coalesce(pta.not_fully_allocated_amount_to_ps_usd, 0), 2) as not_fully_allocated_amount_to_ps_usd,
        round(iff(pti.is_not_fully_allocated = true, coalesce(div0(bpt.amount, bpt.fixerio_rate), 0), 0), 2) as not_fully_allocated_amount_usd,
        -- count(iff(pti.is_not_fully_allocated = true, bpt.payment_transaction_id, null)) as count_not_fully_allocated_transactions,
        round(not_fully_allocated_amount_usd - not_fully_allocated_amount_to_ps_usd, 2) as amount_to_be_allocated_usd,
        round(
            transactions_amount_usd
            - amount_allocated_to_ps_usd
            - amount_allocated_to_balance_usd
            - amount_refunded_usd
            - amount_to_be_allocated_usd, 2
        ) as delta

    from {{ ref('base_deel_payments__payment_transactions') }} as bpt
        -- check this join with antonin, we have some joins to child so that means some are not ps, should we include too?
        left join aggregated_allocations as pta
            on bpt.payment_transaction_id = pta.payments_transaction_id
        left join pti
            on bpt.payment_transaction_id = pti.payments_transaction_id
        left join {{ ref('base_organization') }} as org
            on pti.organization_id = org.organization_id
    group by all
)

select *
from final

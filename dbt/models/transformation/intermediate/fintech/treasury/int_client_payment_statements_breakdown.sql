-- int_client_payment_statements_breakdown

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'fintech',
    tags = ['daily']
) }}

with transactions_per_invoice as (
    select
        pta.invoice_id as payment_statement_id,
        array_agg(pta.payments_transaction_id) as payment_transactions_agg
    from {{ ref('int_payments_transaction_allocations') }} as pta
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['org.organization_id', 'org.has_paygroup_tag', 'cps.payment_statement_id']) }} as unique_key,
        cps.organization_id,
        org.has_paygroup_tag,
        cps.is_org_to_be_allocated_since_2024,
        cps.payment_statement_id,
        cps.payment_method,
        cps.status,
        cps.created_at,
        cps.payment_currency,
        tpi.payment_transactions_agg,
        cps.reconciliation_status != 'FULLY_RECONCILED' or cps.reconciliation_status is null as is_ps_not_fully_reconciled,
        iff(is_ps_not_fully_reconciled, coalesce(cps.payment_amount_due_usd, 0) - coalesce(cps.reconciled_amount_usd, 0), 0)
            as unallocated_amount_usd,
        coalesce(cps.payment_adjustment_amount_usd, 0) as payment_adjustment_amount_usd,
        coalesce(cps.payment_amount_due_usd, 0) as payment_amount_due_usd,
        coalesce(cps.payment_amount_usd, 0) as payment_amount_usd
    from {{ ref('int_client_payment_statements') }} as cps
        left join {{ ref('base_organization') }} as org
            on cps.organization_id = org.organization_id
        left join transactions_per_invoice as tpi
            on cps.payment_statement_id = tpi.payment_statement_id
    group by all
)

select *
from final

-- int_payments_transaction_allocations

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with payments_transaction_allocations as (
    select *
    from {{ ref('stg_deel_client_payments__payments_transaction_allocations') }}
),

payments_transaction_allocations__payment_statement as (/*payment statements from allocation tool*/
    select
        pta.payments_transaction_allocations_id,
        pta.amount as amount_allocated_to_ps,
        pta.amount * div0(ps.amount_usd, ps.amount) as amount_allocated_to_ps_usd,
        ps.ref

    from payments_transaction_allocations as pta
        left join {{ ref('int_payment_statements') }} as ps
            on pta.invoice_id = ps.invoice_id
    where
        pta.resource_type = 'PAYMENT_STATEMENT'
        and pta.amount is not null
),

payments_transaction_allocations__client_balance as (/*client balances from allocation tool*/
    select
        pta.payments_transaction_allocations_id,
        pta.amount as amount_allocated_to_balance,
        pta.amount * div0(cb.amount_usd, cb.amount) as amount_allocated_to_balance_usd
    from payments_transaction_allocations as pta
        left join {{ ref('int_client_balance_transactions') }} as cb
            on pta.invoice_id = cb.client_balance_transaction_id
    where
        pta.resource_type = 'CLIENT_BALANCE'
        and pta.amount is not null
),

payments_transaction_allocations__manual_refunds as (/* amount from manual refunds */
    select
        pta.payments_transaction_allocations_id,
        pta.amount as amount_refunded,
        pta.amount * div0(ci.amount_usd, ci.amount) as amount_refunded_usd,
        ci.ref

    from payments_transaction_allocations as pta
        left join {{ ref('int_child_invoices') }} as ci
            on pta.invoice_id = ci.invoice_id
    where
        pta.resource_type = 'MANUAL_REFUND'
        and pta.amount is not null
),

automatically_reconciled as ( /* to obtain amounts that are automatically reconciled */
    select distinct
        payment_transaction_id,
        invoice_id
    from {{ ref('stg_deel_public__profile_events') }}
    where
        type = 'payments.transaction.linked'
        and actor_type is null
),

paygroup_child_invoice as (
    select
        distinct
        parent_invoice_id
    from {{ ref('int_child_invoices') }}
    where type = 'PAYGROUP'
),

final as (
    select
        -- IDs
        pta.payments_transaction_allocations_id,
        pta.payments_transaction_id,
        pta.resource_type,
        pta.invoice_id,
        coalesce(ps.ref, mr.ref) as invoice_ref,
        pta.external_resource_id,
        -- Strings
        pta.reason,
        pta.note,
        -- Numerics
        pta.amount,
        ps.amount_allocated_to_ps,
        ps.amount_allocated_to_ps_usd,
        cb.amount_allocated_to_balance,
        cb.amount_allocated_to_balance_usd,
        mr.amount_refunded,
        mr.amount_refunded_usd,
        count(distinct pta.invoice_id) over (partition by pta.payments_transaction_id) as count_invoices_allocated,

        -- Booleans
        ar.invoice_id is not null as is_automatically_reconciled,
        iff(pc.parent_invoice_id is not null, true, false) as is_paygroup_invoice,

        -- Dates

        -- Timestamps
        pta.created_at
        -- Semi-structured data

    from payments_transaction_allocations as pta
        left join payments_transaction_allocations__payment_statement as ps
            on pta.payments_transaction_allocations_id = ps.payments_transaction_allocations_id
        left join payments_transaction_allocations__client_balance as cb
            on pta.payments_transaction_allocations_id = cb.payments_transaction_allocations_id
        left join payments_transaction_allocations__manual_refunds as mr
            on pta.payments_transaction_allocations_id = mr.payments_transaction_allocations_id
        left join automatically_reconciled as ar
            on
                pta.invoice_id = ar.invoice_id
                and pta.payments_transaction_id = ar.payment_transaction_id
        left join paygroup_child_invoice as pc
            on pc.parent_invoice_id = pta.invoice_id
)

select * from final

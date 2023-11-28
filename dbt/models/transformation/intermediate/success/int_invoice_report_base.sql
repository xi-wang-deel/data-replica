-- int_invoice_report_base.sql

{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'invoice_report_base_id',
    tags = ['hourly', 'success']
) }}

with base_invoice_report as (
    select
        t.organization_id,
        inv.team_id,
        inv.eor_team_id,
        tp.profile_id,
        tp.role,
        inv.contract_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.type,
        inv.parent_invoice_id,
        inv.receivable_status,
        inv.due_date,
        inv.paid_at,
        inv.first_frontend_pending_at,
        inv.amount_usd,
        parent_inv.payment_amount_usd as parent_payment_amount_usd,
        parent_inv.payment_method as parent_payment_method,
        parent_inv.status as parent_status
    from {{ ref('base_invoices') }} inv
        left join {{ ref('base_invoices') }} parent_inv
            on parent_inv.invoice_id = inv.parent_invoice_id
        join {{ ref('stg_deel_public__team_profiles') }} tp
            on tp.team_id = inv.team_id
        left join {{ ref('stg_deel_public__teams') }} t
            on t.team_id = inv.team_id
        join {{ ref('stg_deel_public__contract') }} c -- remove deleted contracts
            on c.contract_id = inv.contract_id
    where
        inv.receivable_status in ('pending', 'overdue', 'processing')
),

count_processing_per_parent as (
    select
        parent_invoice_id,
        count(distinct invoice_oid) as count_per_parent
    from {{ ref('base_invoices') }}
    where receivable_status = 'processing'
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['br.profile_id', 'br.invoice_id']) }} as invoice_report_base_id,
        br.organization_id,
        br.team_id,
        br.eor_team_id,
        br.profile_id,
        br.role,
        br.contract_id,
        br.invoice_id,
        br.invoice_oid,
        br.parent_invoice_id,
        cpp.count_per_parent,
        br.receivable_status,
        br.due_date,
        br.amount_usd,
        br.parent_payment_amount_usd,
        br.parent_payment_method,
        case
            when br.receivable_status = 'overdue' then br.due_date
            when br.receivable_status = 'pending' then br.first_frontend_pending_at
            when br.receivable_status = 'processing' then br.paid_at
        end as min_status_change_at
    from base_invoice_report br
        left join count_processing_per_parent cpp
            on cpp.parent_invoice_id = coalesce(br.parent_invoice_id, br.invoice_id)
    where
        (br.receivable_status in ('pending', 'overdue')
            and br.role not in ('ADMIN', 'CONTROLLER')) = false
        and (br.receivable_status in ('processing')
            and br.parent_payment_method not in ('bank_transfer', 'transferwise', 'coinbase', 'mercury_wire')) = false
        and (br.receivable_status in ('processing')
            and br.parent_status not in ('processing')) = false
        and (br.receivable_status in ('overdue')
            and br.type in ('EOR_DEPOSIT', 'GP_DEPOSIT_STATEMENT', 'SHIELD_DEPOSIT')) = false
)

select *
from final

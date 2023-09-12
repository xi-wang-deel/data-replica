-- invoice_report_base.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'invoice_report_base_id',
    tags = ['hourly', 'success']
) }}

with base_invoice_report as (
    select
        bt.organization_id,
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
        inv.amount_usd,
        parent_inv.payment_amount_usd as parent_payment_amount_usd,
        parent_inv.payment_method as parent_payment_method,
        parent_inv.status as parent_status
    from {{ ref('base_invoices') }} inv
        left join {{ ref('base_invoices') }} parent_inv
            on parent_inv.invoice_id = inv.parent_invoice_id
        join {{ ref('stg_deel_public__team_profiles') }} tp
            on tp.team_id = inv.team_id
        left join {{ ref('base_team') }} bt
            on bt.team_id = inv.team_id
        join {{ ref('fact_contracts') }} fc -- remove deleted contracts
            on fc.contract_id = inv.contract_id
    where
        inv.receivable_status in ('pending', 'overdue', 'processing')
),

earliest_pending_status as (
    select
        invoice_id,
        min(dbt_valid_from) as min_pending_start
    from {{ ref('invoices_snapshot') }}
    where status = 'pending'
        and shield_shielded_status = 'pending'
        and contract_id > 0
        and amount > 0
        and deleted_at is null
        and _fivetran_deleted = false
    group by 1
),

count_processing_per_parent as (
    select
        parent_invoice_id,
        count(distinct invoice_oid) as count_per_parent
    from {{ ref('base_invoices') }}
    where receivable_status = 'processing'
    group by 1
)

select
    {{ dbt_utils.surrogate_key(['br.profile_id', 'br.invoice_id']) }} as invoice_report_base_id,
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
        when br.receivable_status = 'pending' then eps.min_pending_start
        when br.receivable_status = 'processing' then br.paid_at
    end as min_status_change_at
from base_invoice_report br
    left join earliest_pending_status eps
        on eps.invoice_id = br.invoice_id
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

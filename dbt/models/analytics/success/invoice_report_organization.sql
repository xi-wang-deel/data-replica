{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'organization_id',
    tags = ['hourly', 'success']
) }}

-- Description:
-- Organization aggregation of invoices payable.

with report_deduped as ( -- remove duplicate records from base table so that sum on amount only includes a single record for an invoice
    select distinct
        organization_id,
        team_id,
        eor_team_id,
        contract_id,
        invoice_id,
        invoice_oid,
        parent_invoice_id,
        count_per_parent,
        receivable_status,
        due_date,
        amount_usd,
        parent_payment_amount_usd,
        min_status_change_at
    from {{ ref('invoice_report_base') }}
),

processing_parents as (
    select
        organization_id,
        parent_invoice_id,
        min(min_status_change_at) as min_status_change_at,
        avg(parent_payment_amount_usd) as payment_amount_usd
    from
        report_deduped
    where receivable_status = 'processing'
    group by 1,2
    having avg(count_per_parent) = count(distinct invoice_id)
),

org_processing as (
    select
        organization_id,
        min(min_status_change_at) as min_processing_start,
        count(distinct parent_invoice_id) as count_processing_invoices,
        sum(payment_amount_usd) as usd_amount_processing_invoices
    from processing_parents
    group by 1
),

org_pending_overdue as (
    select
        organization_id,
        min(iff(receivable_status = 'overdue', min_status_change_at, null)) as min_overdue_start,
        count(distinct iff(receivable_status = 'overdue', invoice_id, null)) as count_overdue_invoices,
        round(sum(iff(receivable_status = 'overdue', amount_usd, 0)), 2) as usd_amount_overdue_invoices,
        min(iff(receivable_status = 'overdue' and eor_team_id is not null, min_status_change_at, null)) as min_eor_overdue_start,
        count(distinct iff(receivable_status = 'overdue' and eor_team_id is not null, invoice_id, null)) as count_eor_overdue_invoices,
        round(sum(iff(receivable_status = 'overdue' and eor_team_id is not null, amount_usd, 0)), 2) as usd_amount_eor_overdue_invoices,
        min(iff(receivable_status = 'pending', min_status_change_at, null)) as min_pending_start,
        count(distinct iff(receivable_status = 'pending', invoice_id, null)) as count_pending_invoices,
        round(sum(iff(receivable_status = 'pending', amount_usd, 0)), 2) as usd_amount_pending_invoices
    from report_deduped
    group by 1
),

final as (
    select
        coalesce(opo.organization_id, op.organization_id) as organization_id,
        opo.min_overdue_start,
        opo.count_overdue_invoices,
        opo.usd_amount_overdue_invoices,
        opo.min_eor_overdue_start,
        opo.count_eor_overdue_invoices,
        opo.usd_amount_eor_overdue_invoices,
        opo.min_pending_start,
        opo.count_pending_invoices,
        opo.usd_amount_pending_invoices,
        op.min_processing_start,
        op.count_processing_invoices,
        op.usd_amount_processing_invoices
    from org_pending_overdue opo
        full outer join org_processing op
            on op.organization_id = opo.organization_id
)

select *
from final
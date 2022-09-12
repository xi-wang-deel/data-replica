{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["hourly", "success"]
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
        receivable_status,
        due_date,
        amount_usd
    from {{ ref('invoice_report_base') }}
)

select
    organization_id,
    count(distinct iff(receivable_status = 'overdue' and eor_team_id is not null, invoice_id, null)) as count_eor_overdue_invoices,
    count(distinct iff(receivable_status = 'overdue', invoice_id, null)) as count_overdue_invoices,
    round(sum(iff(receivable_status = 'overdue', amount_usd, 0)), 2) as usd_amount_overdue_invoices,
    count(distinct iff(receivable_status = 'pending', invoice_id, null)) as count_pending_invoices,
    round(sum(iff(receivable_status = 'pending', amount_usd, 0)), 2) as usd_amount_pending_invoices,
    count(distinct iff(receivable_status = 'processing', invoice_id, null)) as count_processing_invoices,
    round(sum(iff(receivable_status = 'processing', amount_usd, 0)), 2) as usd_amount_processing_invoices
from report_deduped
group by 1
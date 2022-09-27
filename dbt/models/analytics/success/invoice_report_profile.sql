{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'invoice_report_profile_id',
    tags = ['hourly', 'success']
) }}

-- Description:
-- Profile level aggregation of invoices payable.
-- This will contain any invoice that a profile is eligible to pay by attribution of team_id.

select
    {{ dbt_utils.surrogate_key(['profile_id', 'organization_id']) }} as invoice_report_profile_id,
    profile_id,
    organization_id,
    min(iff(receivable_status = 'overdue', min_status_change_at, null)) as min_overdue_start,
    count(distinct iff(receivable_status = 'overdue', invoice_id, null)) as count_overdue_invoices,
    round(sum(iff(receivable_status = 'overdue', amount_usd, 0)), 2) as usd_amount_overdue_invoices,
    min(iff(receivable_status = 'overdue' and eor_team_id is not null, min_status_change_at, null)) as min_eor_overdue_start,
    count(distinct iff(receivable_status = 'overdue' and eor_team_id is not null, invoice_id, null)) as count_eor_overdue_invoices,
    round(sum(iff(receivable_status = 'overdue' and eor_team_id is not null, amount_usd, 0)), 2) as usd_amount_eor_overdue_invoices,
    min(iff(receivable_status = 'pending', min_status_change_at, null)) as min_pending_start,
    count(distinct iff(receivable_status = 'pending', invoice_id, null)) as count_pending_invoices,
    round(sum(iff(receivable_status = 'pending', amount_usd, 0)), 2) as usd_amount_pending_invoices,
    min(iff(receivable_status = 'processing', min_status_change_at, null)) as min_processing_start,
    count(distinct iff(receivable_status = 'processing', invoice_id, null)) as count_processing_invoices,
    round(sum(iff(receivable_status = 'processing', amount_usd, 0)), 2) as usd_amount_processing_invoices
from {{ ref('invoice_report_base') }}
group by 1, 2, 3
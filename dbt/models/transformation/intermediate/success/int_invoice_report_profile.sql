-- int_invoice_report_profile.sql

{{ config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'invoice_report_profile_id',
    tags = ['hourly', 'success']
) }}

with processing_parents as (
    select
        profile_id,
        organization_id,
        parent_invoice_id,
        min(min_status_change_at) as min_status_change_at,
        avg(parent_payment_amount_usd) as payment_amount_usd
    from
        {{ ref('int_invoice_report_base') }}
    where receivable_status = 'processing'
    group by 1,2,3
    having avg(count_per_parent) = count(distinct invoice_id)
),

profile_processing as (
    select
        profile_id,
        organization_id,
        min(min_status_change_at) as min_processing_start,
        count(distinct parent_invoice_id) as count_processing_invoices,
        sum(payment_amount_usd) as usd_amount_processing_invoices
    from processing_parents
    group by 1,2
),

profile_pending_overdue as (
    select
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
        round(sum(iff(receivable_status = 'pending', amount_usd, 0)), 2) as usd_amount_pending_invoices
    from {{ ref('int_invoice_report_base') }}
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['coalesce(ppo.profile_id, pp.profile_id)', 'coalesce(ppo.organization_id, pp.organization_id)']) }} as invoice_report_profile_id,
        coalesce(ppo.profile_id, pp.profile_id) as profile_id,
        coalesce(ppo.organization_id, pp.organization_id) as organization_id,
        ppo.min_overdue_start,
        ppo.count_overdue_invoices,
        ppo.usd_amount_overdue_invoices,
        ppo.min_eor_overdue_start,
        ppo.count_eor_overdue_invoices,
        ppo.usd_amount_eor_overdue_invoices,
        ppo.min_pending_start,
        ppo.count_pending_invoices,
        ppo.usd_amount_pending_invoices,
        pp.min_processing_start,
        pp.count_processing_invoices,
        pp.usd_amount_processing_invoices
    from profile_pending_overdue ppo
        full outer join profile_processing pp
            on pp.profile_id = ppo.profile_id
            and pp.organization_id = ppo.organization_id
)

select *
from final

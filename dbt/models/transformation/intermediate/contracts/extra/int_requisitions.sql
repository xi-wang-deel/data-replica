-- int_requisitions.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'contracts',
    tags = ['hourly']
) }}

with sales_touchpoint as (
    select
        sf_accounts.organization_id,
        max(iff(sf_opportunities.product_code_list like '%talent%', true, false)) as has_sales_touchpoint
    from {{ ref('stg_salesforce_deel__accounts') }} as sf_accounts
        left join {{ ref('int_salesforce_opportunities') }} as sf_opportunities
            on sf_accounts.account_id = sf_opportunities.account_id
    group by sf_accounts.organization_id
),

final as (
    select
        -- IDs
        r.requisition_id,
        r.public_id,
        r.organization_id,
        r.approval_policy_id,
        r.created_by_id,
        r.updated_by_id,

        -- Strings
        r.title,
        r.requisition_status,
        r.contract_length_type,
        r.employment_type,
        r.currency,
        r.rate_scale,
        r.work_mode,
        r.job_description,
        r.contract_type,
        r.close_reason,
        r.close_note,
        r.locations,
        array_agg(distinct case when vr.status = 'APPROVED' then v.vendor_name end) as active_assigned_partners,
        r.job_family,
        r.industry,
        r.service_status,

        -- Booleans
        max(iff(c.candidate_id is not null, true, false)) as has_any_candidate,
        max(iff(mrequests.vendor_requisition_matching_request_id is not null, true, false)) as has_automatching_request,
        max(iff(mresults.vendor_requisition_matching_result_id is not null, true, false)) as has_automatching_result,
        coalesce(sales_touchpoint.has_sales_touchpoint, false) as has_sales_touchpoint,
        count(comments.comment_id) > 0 as has_comments,
        count(distinct case when comments.sender_type in ('HIRER', 'VENDOR') then comments.sender_type end) > 1 as has_comments_both_parties,

        -- Numerics
        count(c.candidate_id) as count_of_candidates,
        count(distinct case when c.contract_id is not null then c.candidate_id end) as count_of_candidates_with_contract,
        count(distinct case when c.candidate_status = 'PENDING_APPROVAL' then c.candidate_id end) as count_of_candidates_pending_approval,
        r.quantity,
        r.yoe_min,
        r.hours_per_month,
        r.rate_max,
        r.rate_min,
        count(distinct case when mresults.status = 'ACCEPTED' then mresults.matching_request_id end) as count_of_accepted_automatching_suggestions,

        -- Timestamps
        r.start_date,
        r.end_date,
        r.status_updated_at,
        r.activated_at,
        r.deactivated_at,
        r.created_at,
        r.updated_at
    from {{ ref('stg_deel_vms__requisitions') }} as r
        left join {{ ref('stg_deel_vms__vendor_requisitions') }} as vr
            on r.requisition_id = vr.requisition_id
        left join {{ ref('stg_deel_vms__candidates') }} as c
            on vr.vendor_requisition_id = c.vendor_requisition_id
        left join {{ ref('stg_deel_vms__vendors') }} as v
            on
                vr.vendor_id = v.vendor_id
        left join {{ ref('stg_deel_vms__vendor_requisition_matching_requests') }} as mrequests
            on r.requisition_id = mrequests.requisition_id
        left join {{ ref('stg_deel_vms__vendor_requisition_matching_results') }} as mresults
            on mrequests.vendor_requisition_matching_request_id = mresults.matching_request_id
        left join {{ ref('stg_salesforce_deel__accounts') }} as sf_accounts
            on r.organization_id = sf_accounts.organization_id
        left join sales_touchpoint
            on r.organization_id = sales_touchpoint.organization_id
        left join {{ ref('stg_deel_vms__comments') }} as comments
            on coalesce(vr.vendor_requisition_id, c.candidate_id) = coalesce(comments.vendor_requisition_id, comments.candidate_id)
    group by all
)

select *
from final

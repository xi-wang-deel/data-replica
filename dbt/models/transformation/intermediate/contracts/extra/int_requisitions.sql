-- int_requisitions.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'contracts',
    tags = ['hourly']
) }}

with final as (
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
        array_agg(distinct v.vendor_name) as matched_talent_partners,

        -- Booleans
        max(iff(c.candidate_id is not null, true, false)) as has_any_candidate,

        -- Numerics
        count(c.candidate_id) as count_of_candidates,
        count(distinct case when c.contract_id is not null then c.candidate_id end) as count_of_candidates_with_contract,
        count(distinct case when c.candidate_status = 'PENDING_APPROVAL' then c.candidate_id end) as count_of_candidates_pending_approval,
        r.quantity,
        r.yoe_min,
        r.hours_per_month,
        r.rate_max,
        r.rate_min,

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
                and vr.work_order_vendor_signed_at is not null
    group by all
)

select *
from final

-- dim_vendor_requisitions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

with first_candidate as (
    select
        vendor_requisition_id,
        min(created_at) as first_candidate_created_at
    from {{ ref('stg_deel_vms__candidates') }}
    group by all
),


final as (
    select
        -- IDs
        vr.vendor_requisition_id,
        vr.public_id,
        vr.organization_vendor_id,
        vr.vendor_id,
        vr.requisition_id,
        vr.created_by_id,
        vr.updated_by_id,
        vr.work_order_vendor_signed_by_profile_id,
        vr.work_order_hirer_signed_by_profile_id,
        vr.status_updated_by_profile_id,

        -- Strings
        vr.status,
        vr.fee_title,
        vr.fee_description,
        vr.work_order_status,
        vr.work_order_hirer_signer_ip,
        vr.work_order_vendor_signer_ip,
        vr.work_order_vendor_signature,
        vr.work_order_hirer_signature,
        vr.vendor_source,

        -- Numbers
        iff(vr.created_at > '2024-09-13', timediff(day, iff(vr.status = 'APPROVED', vr.status_updated_at, null), c.first_candidate_created_at), null)
            as days_to_first_candidate_submission,

        -- Timestamps
        vr.work_order_status_updated_at,
        vr.work_order_created_at,
        vr.work_order_vendor_signed_at,
        vr.work_order_hirer_signed_at,
        vr.status_updated_at,
        vr.created_at,
        vr.updated_at

    from {{ ref('stg_deel_vms__vendor_requisitions') }} as vr
        left join first_candidate as c
            on vr.vendor_requisition_id = c.vendor_requisition_id
)


select *
from final

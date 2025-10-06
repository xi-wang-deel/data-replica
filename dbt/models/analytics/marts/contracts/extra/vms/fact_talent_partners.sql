-- fact_talent_partners.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['v.vendor_id', 'ov.organization_id']) }} as unique_key,
        v.vendor_id,
        v.public_id,
        v.organization_id as talent_partner_organization_id,
        ov.organization_id,
        v.acknowledged_by_profile_id,

        -- Strings
        v.vendor_name,
        v.vendor_status,
        ov.organization_vendor_status,
        v.website_url,
        v.linkedin_url,
        v.logo_url,
        v.public_email,
        v.notification_email,
        v.vendor_description,

        -- Numbers
        count(r.requisition_id) as count_of_requisitions,
        count(distinct case when r.requisition_status = 'ACTIVE' then r.requisition_id end) as count_of_active_requisitions,
        count(distinct case when r.has_any_candidate = true then r.requisition_id end) as count_of_requisitions_w_candidates,

        -- Booleans
        max(iff(c.candidate_id is not null, true, false)) as has_submitted_any_candidate,
        ov.is_visible as is_vendor_visible,

        -- Timestamps
        v.created_at,
        v.updated_at,
        ov.status_updated_at as organization_vendor_status_updated_at,
        v.acknowledged_at

    from {{ ref('stg_deel_vms__vendors') }} as v
        left join {{ ref('stg_deel_vms__organization_vendors') }} as ov
            on v.vendor_id = ov.vendor_id
        left join {{ ref('stg_deel_vms__vendor_requisitions') }} as vr
            on v.vendor_id = vr.vendor_id
        left join {{ ref('int_requisitions') }} as r
            on vr.requisition_id = r.requisition_id
        left join {{ ref('stg_deel_vms__candidates') }} as c
            on vr.vendor_requisition_id = c.vendor_requisition_id
    where v.organization_id not in ('8471', '34305') -- remove test orgs
    group by all
)

select *
from final

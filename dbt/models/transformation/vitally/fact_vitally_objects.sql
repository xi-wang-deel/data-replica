{{
  config(
    materialized = 'table',
    schema = 'success',
    unique_key = 'fact_vitally_objects_id',
    tags = ['hourly']
  )
}}

-- Todo: Revisit the boolean and timestamp for inbound/outbound and CSM sent/received - decide which to use and delete the other.

with int_vitally_objects as (
    select *
    from {{ ref('int_vitally_objects') }}
),

vitally_categories as (
    select *
    from {{ ref('stg_vitally_deel__category') }}
),

vitally_admins as (
    select *
    from {{ ref('stg_vitally_deel__admins') }}
),

vitally_accounts as (
    select *
    from {{ ref('stg_vitally_deel__accounts') }}
    where organization_id is not null
),

vitally_objects as (
    select
        vo.*,
        vad.email,
        vac.organization_id
    from int_vitally_objects as vo
        left join vitally_admins as vad
            on vad.user_id = vo.assignee_id
        left join vitally_accounts as vac
            on vac.account_id = vo.account_id
    where vo.archived_at is null -- remove archived notes and tasks from fact table
),

final as (
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['vo.vitally_object_id', 'coalesce(vac.organization_id, vo.organization_id)', 'coalesce(vad_assignee.email, vac.sf_csm_email)']) }} as fact_vitally_objects_id,
        vo.vitally_object_id,
        coalesce(vac.organization_id, vo.organization_id) as organization_id,
        iff(vac.sf_csm_email = coalesce(vad_assignee.email, vac.sf_csm_email), vac.organization_id, null) as current_organization_id,
        vac.sf_csm_id as current_csm_id,
        vo.category_id,
        coalesce(vo.assignee_id, vac.sf_csm_email) as assignee_id,

        -- Strings
        vad_csm.name as current_csm_name,
        vad_csm.email as current_csm_email,
        coalesce(vad_assignee.name, vad_csm.name) as assignee_name,
        coalesce(vad_assignee.email, vad_csm.email) as assignee_email, -- include emails for join to internal Deel employees
        vcat.name as category_name,
        vo.type,
        vo.vitally_link,
        vo.title,
        vo.description,
        vo.project_name,
        vo.stage,
        vo.false_handoff_reason,
        vac.onboarding_status,

        -- Numerics
        vo.number_of_eors,
        iff(current_organization_id is not null, vac.health_score, null) as health_score,
        vac.initial_mrr,

        -- Booleans
        iff(current_organization_id is not null, vac.is_contacted_in_last_30d, null) as is_contacted_in_last_30d,
        iff(current_organization_id is not null, vac.has_responded_in_last_30d, null) as has_responded_in_last_30d,
        iff(current_organization_id is not null, vac.has_csm_sent_in_last_30d, null) as has_csm_sent_in_last_30d,
        iff(current_organization_id is not null, vac.has_csm_received_in_last_30d, null) as has_csm_received_in_last_30d,
        vo.is_qbr_declined,
        vac.is_organization_churned_vitally,

        -- Dates
        vo.offboarding_date,
        vo.due_date,
        vo.completed_date,
        vac.obm_assigned_date,
        vac.onboarding_complete_date,

        -- Timestamps
        vac.last_outbound_message_at,
        vac.last_inbound_message_at,
        vac.last_csm_message_sent_at,
        vac.last_csm_message_received_at,
        vo.created_at,

        -- JSON
        vo.tags
    from vitally_accounts as vac
        full outer join vitally_objects as vo
            on vac.account_id = vo.account_id
            and vac.sf_csm_email = vo.email
        left join vitally_categories as vcat
            on vcat.category_id = vo.category_id
        left join vitally_admins as vad_assignee
            on vad_assignee.user_id = vo.assignee_id
        left join vitally_admins as vad_csm
            on vad_csm.email = vac.sf_csm_email
)

select *
from final

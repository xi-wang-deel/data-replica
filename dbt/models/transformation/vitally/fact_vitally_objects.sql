{{
  config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = 'fact_vitally_objects_id',
    tags = ['hourly']
  )
}}

with vitally_categories as (
    select *
    from {{ ref('stg_vitally_api__category') }}
),

vitally_admins as (
    select *
    from {{ ref('stg_vitally_api__admins') }}
),

vitally_accounts as (
    select *
    from {{ ref('stg_vitally_api__accounts') }}
    where organization_id is not null
),

vitally_objects as (
    select
        vo.*,
        vad.email,
        vac.organization_id
    from {{ ref('int_vitally_objects') }} vo
        left join vitally_admins vad
            on vad.user_id = vo.assignee_id
        left join vitally_accounts vac
            on vac.account_id = vo.account_id
    where vo.archived_at is null -- remove archived notes and tasks from fact table
),

vitally_objects_expanded as (
    select
        {{ dbt_utils.surrogate_key(['vo.vitally_object_id', 'coalesce(vac.organization_id, vo.organization_id)', 'coalesce(vad_assignee.email, vac.sf_csm_email)']) }} as fact_vitally_objects_id,
        vo.vitally_object_id,
        coalesce(vac.organization_id, vo.organization_id) as organization_id,
        iff(vac.sf_csm_email = coalesce(vad_assignee.email, vac.sf_csm_email), vac.organization_id, null) as current_organization_id,
        vac.sf_csm_id as current_csm_id,
        vad_csm.name as current_csm_name,
        vad_csm.email as current_csm_email,
        vo.category_id,
        coalesce(vo.assignee_id, vac.sf_csm_email) as assignee_id,
        coalesce(vad_assignee.name, vad_csm.name) as assignee_name,
        coalesce(vad_assignee.email, vad_csm.email) as assignee_email, -- include emails for join to internal Deel employees
        vcat.name as category_name,
        vo.type,
        vo.vitally_link,
        vo.title,
        vo.description,
        vo.tags,
        vo.project_name,
        vo.stage,
        vo.number_of_eors,
        vo.offboarding_date,
        iff(current_organization_id is not null, vac.health_score, null) as health_score,
        iff(current_organization_id is not null, vac.is_contacted_in_last_30d, null) as is_contacted_in_last_30d,
        iff(current_organization_id is not null, vac.has_responded_in_last_30d, null) as has_responded_in_last_30d,
        vo.is_qbr_declined,
        vac.is_organization_churned_vitally,
        vo.due_date,
        vo.completed_date,
        vac.last_outbound_message_at,
        vac.last_inbound_message_at,
        vo.created_at
    from vitally_accounts vac
        full outer join vitally_objects vo
            on vac.account_id = vo.account_id
            and vac.sf_csm_email = vo.email
        left join vitally_categories vcat
            on vcat.category_id = vo.category_id
        left join vitally_admins vad_assignee
            on vad_assignee.user_id = vo.assignee_id
        left join vitally_admins vad_csm
            on vad_csm.email = vac.sf_csm_email
)

select *
from vitally_objects_expanded

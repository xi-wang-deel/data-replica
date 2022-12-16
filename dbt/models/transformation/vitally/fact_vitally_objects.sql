{{
  config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = 'fact_vitally_objects_id',
    tags = ['hourly']
  )
}}

with vitally_objects as (
    select *
    from {{ ref('int_vitally_objects') }}
),

vitally_categories as (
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
),

base_sf_orgs as ( -- todo - refactor the salesforce component
    select
        psa.organization_id,
        ssu.user_email as manager_email
    from {{ active_snapshot('salesforce_accounts_snapshot') }} psa
        left join {{ ref('active_salesforce_accounts') }} ssa
            on ssa.account_id = psa.sf_account_id
        join {{ ref('active_salesforce_users') }} ssu
            on ssu.user_id = ssa.sf_onboarding_manager_id
    where ssu.user_email is not null

    union all

    select
        psa.organization_id,
        ssu.user_email as manager_email
    from {{ active_snapshot('salesforce_accounts_snapshot') }} psa
        left join {{ ref('active_salesforce_accounts') }} ssa
            on ssa.account_id = psa.sf_account_id
        join {{ ref('active_salesforce_users') }} ssu
            on ssu.user_id = ssa.csm_id
    where ssu.user_email is not null
),

sf_orgs as (
    select distinct
        so.organization_id,
        so.manager_email,
        vad.name as manager_name
    from base_sf_orgs as so
        left join vitally_admins as vad
            on vad.email = so.manager_email
),

base_vitally_objects as (
    select
        vo.vitally_object_id,
        vac.organization_id,
        vo.category_id,
        vo.assignee_id,
        vad.name as assignee_name,
        vad.email as assignee_email, -- include emails for join to internal Deel employees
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
        vac.health_score,
        vac.is_contacted_in_last_30d,
        vac.has_responded_in_last_30d,
        vo.due_date,
        vo.completed_date,
        vac.last_outbound_message_at,
        vac.last_inbound_message_at,
        vo.created_at
    from vitally_objects vo
        left join vitally_categories vcat
            on vcat.category_id = vo.category_id
        left join vitally_admins vad
            on vad.user_id = vo.assignee_id
        left join vitally_accounts vac
            on vac.account_id = vo.account_id
),

final_vitally_objects as (
    select
        {{ dbt_utils.surrogate_key(['vo.vitally_object_id', 'so.organization_id', 'coalesce(vo.assignee_email, so.manager_email)']) }} as fact_vitally_objects_id,
        vo.vitally_object_id,
        so.organization_id,
        vo.category_id,
        vo.assignee_id,
        coalesce(vo.assignee_name, so.manager_name) as assignee_name,
        coalesce(vo.assignee_email, so.manager_email) as assignee_email,
        vo.category_name,
        vo.type,
        vo.vitally_link,
        vo.title,
        vo.description,
        vo.tags,
        vo.project_name,
        vo.stage,
        vo.number_of_eors,
        vo.offboarding_date,
        vo.health_score,
        vo.is_contacted_in_last_30d,
        vo.has_responded_in_last_30d,
        vo.due_date,
        vo.completed_date,
        vo.last_outbound_message_at,
        vo.last_inbound_message_at,
        vo.created_at
    from sf_orgs so
        left join base_vitally_objects vo
            on vo.organization_id = so.organization_id
            and vo.assignee_email = so.manager_email
)

select *
from final_vitally_objects

-- cs_leaderboard

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'cs_leaderboard_id',
    enabled = false
  )
}}

with vitally_accounts as (
    select *
    from {{ ref('stg_vitally_deel__accounts') }}
    where organization_id is not null
),

vitally_categories as (
    select *
    from {{ ref('stg_vitally_deel__category') }}
),

vitally_admins as (
    select *
    from {{ ref('stg_vitally_deel__admins') }}
),

salesforce_users as (
    select
        email as user_email,
        sub_department
    from {{ ref('stg_salesforce_deel__users') }}
),

vitally_objects as ( -- bring in email to the objects table because we use email from admin again in final cte
    select
        vo.*,
        vad.email,
        vac.organization_id
    from {{ ref('int_vitally_objects') }} as vo
        left join vitally_admins as vad
            on vo.assignee_id = vad.user_id
        left join vitally_accounts as vac
            on vo.account_id = vac.account_id
),

vo_unioned as (
    select
        'csm' as leaderboard_type,
        vo.*,
        coalesce(vo.email, vac.sf_csm_email) as email_combined,
        coalesce(vo.organization_id, vac.organization_id) as organization_combined,
        vac.sf_csm_email = coalesce(vac.sf_csm_email, vo.email) as is_current_assignment
    from vitally_accounts as vac
        full outer join vitally_objects as vo
            on
                vac.account_id = vo.account_id
                and vac.sf_csm_email = vo.email
        inner join salesforce_users as sf
            on
                sf.user_email = email_combined
                and sf.sub_department = 'Customer Success'

    union all

    select
        'obm' as leaderboard_type,
        vo.*,
        coalesce(vo.email, vac.obm_email) as email_combined,
        coalesce(vo.organization_id, vac.organization_id) as organization_combined,
        vac.obm_email = coalesce(vac.obm_email, vo.email) as is_current_assignment
    from vitally_accounts as vac
        full outer join vitally_objects as vo
            on
                vac.account_id = vo.account_id
                and vac.obm_email = vo.email
        inner join salesforce_users as sf
            on
                sf.user_email = email_combined
                and sf.sub_department = 'Onboarding'

    union all

    select
        'support' as leaderboard_type,
        vo.*,
        coalesce(vo.email, vac.obm_email) as email_combined,
        coalesce(vo.organization_id, vac.organization_id) as organization_combined,
        vac.obm_email = coalesce(vac.obm_email, vo.email) as is_current_assignment
    from vitally_accounts as vac
        full outer join vitally_objects as vo
            on
                vac.account_id = vo.account_id
                and vac.obm_email = vo.email
        inner join salesforce_users as sf
            on
                sf.user_email = email_combined
                and sf.sub_department = 'Support'
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['vo.vitally_object_id', 'vo.organization_combined', 'vad.email', 'vo.leaderboard_type']) }}
            as cs_leaderboard_id,
        vo.organization_combined as organization_id,
        vo.vitally_object_id,
        vo.category_id,

        -- Strings
        vad.name as assignee_name,
        vad.email as assignee_email, -- include emails for join to internal Deel employees
        vac.obm_manager_email,
        vcat.name as category_name,
        vo.type,
        vo.vitally_link,
        vo.title,
        vo.description,
        vo.project_name,
        vo.stage,
        vo.false_handoff_reason,
        vac.onboarding_status,
        vac.handoff_tier,
        vac.cs_customer_tier,
        vo.leaderboard_type,

        -- Numerics
        vo.number_of_eors,
        vac.health_score,
        vac.initial_mrr,

        -- Booleans
        vac.has_csm_sent_in_last_30d,
        vac.has_csm_received_in_last_30d,
        vo.is_qbr_declined,
        vac.is_organization_churned_vitally,
        vo.is_current_assignment,
        vac.is_onboarding_abandoned,
        vac.is_onboarding_abandonment_addressable,

        -- Dates
        vo.offboarding_date,
        vo.due_date,
        vo.completed_date,
        vac.obm_assigned_date,
        vac.onboarding_complete_date,
        vac.onboarding_abandonment_date,


        -- Timestamps
        vac.onboarding_check_list_completed_at,
        vac.last_csm_message_sent_at,
        vac.last_csm_message_received_at,
        vo.created_at,

        -- JSON
        vo.tags
    from vo_unioned as vo
        left join vitally_accounts as vac
            on
                vo.organization_combined = vac.organization_id
                and vo.is_current_assignment = true
        left join vitally_categories as vcat
            on vo.category_id = vcat.category_id
        left join vitally_admins as vad
            on vo.email_combined = vad.email
    where assignee_email is not null

)

select *
from final

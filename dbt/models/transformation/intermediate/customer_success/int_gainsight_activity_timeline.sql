-- int_gainsight_activity_timeline.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['gainsight']
  )
}}

with activity_timeline as (
    select *
    from {{ ref('stg_gainsight_deel__activity_timeline') }}
),

current_onboarding_timeline as (
    select
        context_id,
        activity_date as gainsight_latest_activity_date,
        notes_plain_text as current_notes_plain_text,
        onboarding_delay_reason as current_onboarding_delay_reason,
        onboarding_timeline_update_type as current_onboarding_timeline_update_type
    from {{ ref('stg_gainsight_deel__activity_timeline') }}
    where type_name = 'Onboarding Timeline Update'
    qualify row_number() over (partition by context_id order by activity_date desc) = 1
),

gs_user as (
    select
        gs_user_id,
        sf_user_id,
        email as user_email
    from {{ ref('stg_gainsight_deel__user') }}
),

salesforce_users as (
    select
        user_id,
        title,
        cs_role
    from {{ ref('int_salesforce_users') }}
),

gs_company as (
    select
        gs_company_id,
        sf_account_id,
        organization_id
    from {{ ref('stg_gainsight_deel__company') }}
),

final as (
    select
        -- IDs
        act.activity_timeline_id,
        act.sf_creator_id,
        act.sf_last_modifier_id,
        act.gs_creator_id,
        act.activity_id,
        act.gs_owner_id,
        gs_user.sf_user_id as sf_owner_id,
        gs_user.user_email as owner_email,
        act.gs_company_id,
        act.sf_account_id,
        gs_company.organization_id,

        -- Strings
        act.user_email,
        act.user_name,
        su.title as account_csm_job_title,
        su.cs_role as cs_role,
        case when su.cs_role like '%director%' or su.cs_role = 'head_of_cs' then 1 end as is_director_lead,
        case when su.cs_role like '%manager%' then 1 end as is_manager_lead,
        case when su.cs_role like '%csm%' then 1 end as is_csm_lead,
        act.notes_plain_text,
        act.type_name,
        act.reporting_category,
        act.source,
        act.notes,
        act.subject,
        act.notes_context,
        act.notes_one_line_description,
        act.context_id as success_plan_id,
        act.onboarding_delay_reason,
        act.onboarding_timeline_update_type,
        act.escalation_link,
        onboarding.current_notes_plain_text,
        onboarding.current_onboarding_delay_reason,
        onboarding.current_onboarding_timeline_update_type,

        -- Booleans
        act.is_client_visit_request_approval,
        act.is_escalation,
        act.is_future_expansion_opp,
        act.is_gp_pitch,
        act.is_sent_to_slack,
        act.has_the_issue_been_escalated,
        act.is_issue_raised_in_fast_lane,
        act.is_addressable,
        act.is_prod_ops_feedback_logged,
        act.is_approved,
        act.is_integration_live,
        act.is_declined_qbr_meeting,
        act.is_submitted_referral,
        act.is_decision_maker_attended,

        -- Dates
        act.activity_date,
        act.created_date,
        onboarding.gainsight_latest_activity_date,

        -- Timestamps
        act.activity_at,
        act.created_at,
        act.updated_at,
        act._fivetran_synced

    from activity_timeline as act
        left join gs_user as gs_user
            on act.gs_owner_id = gs_user.gs_user_id
        left join gs_company as gs_company
            on act.gs_company_id = gs_company.gs_company_id
        left join current_onboarding_timeline as onboarding
            on act.context_id = onboarding.context_id
        left join salesforce_users as su
            on gs_user.sf_user_id = su.user_id
)

select *
from final

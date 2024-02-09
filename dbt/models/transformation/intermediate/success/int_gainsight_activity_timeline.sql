-- int_gainsight_activity_timeline.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    tags = ['gainsight']
  )
}}

with activity_timeline as (
    select *
    from {{ ref('stg_gainsight_deel__activity_timeline') }}
),

gs_user as (
    select
        gs_user_id,
        sf_user_id,
        email as user_email
    from {{ ref('stg_gainsight_deel__user') }}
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
        act.sf_user_id,

        -- Strings
        act.user_email,
        act.notes_plain_text,
        act.type_name,
        act.reporting_category,
        act.source,
        act.notes,
        act.user_name,
        act.subject,
        act.notes_context,
        act.notes_one_line_description,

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
)

select *
from final

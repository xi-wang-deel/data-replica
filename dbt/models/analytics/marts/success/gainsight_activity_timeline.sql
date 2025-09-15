-- gainsight_activity_timeline.sql

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight']
  )
}}

with activity_timeline as (
    select *
    from {{ ref('int_gainsight_activity_timeline') }}
),

final as (
    select
        -- IDs
        activity_timeline_id,
        activity_id,
        gong_conversation_key,
        organization_id,
        sf_owner_id,
        success_plan_id,

        -- Strings
        owner_email,
        owner_name,
        source,
        reporting_category,
        type_name,
        subject,
        notes_one_line_description,
        notes_plain_text,
        current_notes_plain_text,
        notes_context,
        onboarding_delay_reason,
        current_onboarding_delay_reason,
        onboarding_timeline_update_type,
        current_onboarding_timeline_update_type,
        escalation_link,
        external_participants_enriched,
        internal_participants,

        -- Booleans
        is_client_visit_request_approval,
        is_escalation,
        is_future_expansion_opp,
        is_gp_pitch,
        is_sent_to_slack,
        has_the_issue_been_escalated,
        is_issue_raised_in_fast_lane,
        is_addressable,
        is_prod_ops_feedback_logged,
        is_approved,
        is_integration_live,
        is_declined_qbr_meeting,
        is_submitted_referral,
        is_decision_maker_attended,
        is_director_led,
        is_manager_led,
        is_csm_led,
        is_low_engagement,
        is_high_engagement,
        is_high_exec_activity,
        is_last_high_exec_activity,
        is_conversation_host,
        has_scorecard,
        avg_scorecard_score,

        -- Numerics
        duration_in_mins,

        -- Dates
        activity_date,
        created_date,
        gainsight_latest_activity_date,

        -- Timestamps
        activity_at,
        created_at,
        updated_at
    from activity_timeline
)

select *
from final

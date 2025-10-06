-- stg_gainsight_deel__activity_timeline.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as activity_timeline_id,
        created_by as sf_creator_id,
        last_modified_by as sf_last_modifier_id,
        gs_created_by_user_id as gs_creator_id,
        activity_id,
        context_id,
        author_id as gs_owner_id,
        gs_company_id,
        account_id as sf_account_id,
        user_id as sf_user_id,
        external_id,

        -- Strings
        user_email,
        notes_plain_text,
        trim(milestone_type_name) as milestone_type_name,
        context_name as context_name,
        type_name,
        reporting_category,
        source,
        notes,
        user_name,
        subject,
        ant_csm_context_c as notes_context,
        ant_one_line_description_c as notes_one_line_description,
        ant_new_onboarding_delayed_reasons_c as onboarding_delay_reason,
        ant_onboarding_timeline_update_type_c as onboarding_timeline_update_type,
        ant_escalation_link_c as escalation_link,
        internal_attendees as internal_participants,
        external_attendees as external_participants,

        -- Booleans
        ant_client_visit_request_approval_c as is_client_visit_request_approval,
        ant_escalation_c as is_escalation,
        ant_future_expansion_opp_c as is_future_expansion_opp,
        ant_gp_pitch_c as is_gp_pitch,
        ant_sent_to_slack_c as is_sent_to_slack,
        ant_has_the_issue_been_escalated_c as has_the_issue_been_escalated,
        ant_issue_raised_in_fast_lane_c as is_issue_raised_in_fast_lane,
        ant_addressable_c as is_addressable,
        ant_prod_ops_feedback_logged_c as is_prod_ops_feedback_logged,
        ant_approved_c as is_approved,
        ant_integration_live_c as is_integration_live,
        ant_declined_qbr_meeting_c as is_declined_qbr_meeting,
        ant_submitted_referral_c as is_submitted_referral,
        ant_decision_maker_attended_c as is_decision_maker_attended,

        -- Numerics
        duration_in_mins,

        -- Dates
        activity_date::date as activity_date,
        created_date::date as created_date,

        -- Timestamps
        activity_date as activity_at,
        created_date as created_at,
        last_modified_date::date as updated_at,
        _fivetran_synced

    from {{ ref('base_gainsight_deel__activity_timeline') }}
    where
        _fivetran_deleted = false
        and gs_company_id != '1P022G65EFIZJOUFBY3V3PCDAEXHOYI8ZEZ9' -- todo: temp removal due to duplication, 2 companies with matching org_ids
)

select *
from final

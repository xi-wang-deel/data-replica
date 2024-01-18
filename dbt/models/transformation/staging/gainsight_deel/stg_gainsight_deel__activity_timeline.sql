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
        last_modified_by as last_modifier_id,
        gs_created_by_user_id as creator_id,
        activity_id,
        author_id,
        gs_company_id,
        account_id as sf_account_id,
        user_id,

        -- Strings
        user_email,
        notes_plain_text,
        type_name,
        reporting_category,
        source,
        notes,
        user_name,
        subject,
        ant_csm_context_c as notes_context,
        ant_one_line_description_c as notes_one_line_description,

        -- Booleans
        ant_client_visit_request_approval_c,
        ant_escalation_c,
        ant_future_expansion_opp_c,
        ant_gp_pitch_c,
        ant_sent_to_slack_c,
        ant_has_the_issue_been_escalated_c,
        ant_issue_raised_in_fast_lane_c,
        ant_addressable_c,
        ant_prod_ops_feedback_logged_c,
        ant_approved_c,
        ant_integration_live_c,
        ant_declined_qbr_meeting_c,
        ant_submitted_referral_c,
        ant_decision_maker_attended_c,

        -- Dates
        activity_date::date as activity_date,
        created_date::date as created_date,

        -- Timestamps
        activity_date as activity_at,
        created_date as created_at,
        last_modified_date::date as updated_at,
        _fivetran_synced

    from {{ source('gainsight_customer_success', 'activity_timeline') }}
    where _fivetran_deleted = false
)

select *
from final

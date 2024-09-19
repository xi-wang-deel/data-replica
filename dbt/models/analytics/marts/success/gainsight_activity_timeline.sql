-- gainsight_activity_timeline.sql

{{
  config(
    materialized = 'table',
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
        organization_id,
        sf_owner_id,

        -- Strings
        source,
        reporting_category,
        type_name,
        subject,
        notes_one_line_description,
        notes_plain_text,
        notes_context,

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

        -- Dates
        activity_date,
        created_date,

        -- Timestamps
        activity_at,
        created_at,
        updated_at
    from activity_timeline
)

select *
from final

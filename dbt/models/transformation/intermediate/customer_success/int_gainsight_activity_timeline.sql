-- int_gainsight_activity_timeline.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['gainsight']
  )
}}

with gs_activity_timeline as (
    select
        act.activity_timeline_id,
        null as gong_conversation_key,
        act.sf_creator_id,
        act.sf_last_modifier_id,
        act.gs_creator_id,
        act.activity_id,
        act.gs_owner_id,
        gs_user.sf_user_id as sf_owner_id,
        gs_user.email as owner_email,
        act.gs_company_id,
        act.sf_account_id,
        act.external_id,
        act.external_participants as external_participants_enriched,
        act.internal_participants,
        act.user_email,
        act.user_name,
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
        iff(
            (act.type_name = 'Call' or act.type_name = 'Meeting')
            and contains(act.internal_participants, act.user_name),
            true,
            false
        ) as is_conversation_host,
        null as has_scorecard,
        null as avg_scorecard_score,
        act.duration_in_mins,
        act.activity_date,
        act.created_date,
        act.activity_at,
        act.created_at,
        act.updated_at,
        act._fivetran_synced,
        gs_company.organization_id
    from {{ ref('stg_gainsight_deel__activity_timeline') }} as act
        left join {{ ref('stg_gainsight_deel__company') }} as gs_company
            on act.gs_company_id = gs_company.gs_company_id
        left join {{ ref('stg_gainsight_deel__user') }} as gs_user
            on act.gs_owner_id = gs_user.gs_user_id
    -- Removing the gong activities that are here to avoid dups (not all gong activities are in GS)
    where
        act.source != 'Gong IO'
        and act.subject not like '%Gong%'
),

distinct_accounts as (
    select distinct
        account_name,
        account_id,
        organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}
),

gong_activities as (
    select
        gc.*,
        split_part(gc.salesforce_account_id_list, ' | ', 1) as sf_account_id,
        split_part(gc.salesforce_account_name_list, ' | ', 1) as sf_account_name,
        coalesce(org_by_id.organization_id, org_by_name.organization_id) as organization_id,
        case
            -- even if is_meeting is true, we'll consider it a call
            when gc.is_call then 'Call'
            -- the meeting was scheduled, but the call was not registered
            when gc.is_meeting and not gc.is_call then 'Meeting'
        end as type_name
    from {{ ref('int_gong_conversations') }} as gc
        -- join by id first
        left join distinct_accounts as org_by_id
            on sf_account_id = org_by_id.account_id
        -- fallback joins by name
        left join distinct_accounts as org_by_name
            on sf_account_name = org_by_name.account_name
    where
        gc.only_deel_attendees = false
        and gc.number_of_attendees > 1
    qualify row_number() over (
        partition by gc.unique_key order by
            case when org_by_id.organization_id is not null then 1 else 2 end
    ) = 1
),

gong_activities_exploded_sf_user as (
    -- This explodes the activities at participant id level
    select distinct
        regexp_substr(trim(f.value), '\\(SF ID: ([A-Za-z0-9]+)\\)', 1, 1, 'e') as sf_owner_id,
        regexp_substr(trim(f.value), '\\(Participant Type: ([^)]+)\\)', 1, 1, 'e') as participant_type,
        coalesce(participant_type in ('attendee', 'organizer'), false) as is_conversation_host,
        gong_activities.*
    from gong_activities,
        lateral flatten(input => split(gong_activities.internal_participants, ' | ')) as f
),

gong_activity_timeline as (
    select
        {{ dbt_utils.generate_surrogate_key(['unique_key', 'sf_owner_id']) }} as activity_timeline_id,
        conversation_key as gong_conversation_key,
        null as sf_creator_id,
        null as sf_last_modifier_id,
        null as gs_creator_id,
        conversation_id as activity_id,
        null as gs_owner_id,
        sf_owner_id,
        null as owner_email,
        null as gs_company_id,
        sf_account_id,
        null as external_id,
        external_participants_enriched,
        internal_participants,
        null as user_email,
        null as user_name,
        null as notes_plain_text,
        type_name,
        null as reporting_category,
        'Gong' as source,
        null as notes,
        conversation_title as subject,
        null as notes_context,
        null as notes_one_line_description,
        null as success_plan_id,
        null as onboarding_delay_reason,
        null as onboarding_timeline_update_type,
        null as escalation_link,
        null as is_client_visit_request_approval,
        null as is_escalation,
        null as is_future_expansion_opp,
        null as is_gp_pitch,
        null as is_sent_to_slack,
        null as has_the_issue_been_escalated,
        null as is_issue_raised_in_fast_lane,
        null as is_addressable,
        null as is_prod_ops_feedback_logged,
        null as is_approved,
        null as is_integration_live,
        null as is_declined_qbr_meeting,
        null as is_submitted_referral,
        null as is_decision_maker_attended,
        is_conversation_host,
        has_scorecard,
        avg_scorecard_score,
        call_duration_minutes as duration_in_mins,
        conversation_start_date as activity_date,
        conversation_start_date as created_date,
        conversation_start_date::timestamp as activity_at,
        conversation_start_date::timestamp as created_at,
        conversation_start_date::timestamp as updated_at,
        null as _fivetran_synced,
        organization_id
    from gong_activities_exploded_sf_user
),

activities as (
    select *
    from gs_activity_timeline

    union all

    select *
    from gong_activity_timeline
),

current_onboarding_timeline as (
    select
        context_id as success_plan_id,
        activity_date as gainsight_latest_activity_date,
        notes_plain_text as current_notes_plain_text,
        onboarding_delay_reason as current_onboarding_delay_reason,
        onboarding_timeline_update_type as current_onboarding_timeline_update_type
    from {{ ref('stg_gainsight_deel__activity_timeline') }}
    where type_name = 'Onboarding Timeline Update'
    qualify row_number() over (partition by context_id order by activity_date desc) = 1
),


salesforce_users as (
    select
        user_id,
        title,
        cs_role,
        email,
        name
    from {{ ref('int_salesforce_users') }}
),

activities_enriched as (
    select
        act.*,
        su.title as account_csm_job_title,
        su.cs_role,
        su.email,
        su.name,
        cs.csm_segment,
        case when su.cs_role like '%director%' or su.cs_role = 'head_of_cs' then true end as is_director_led,
        case when su.cs_role like '%manager%' then true end as is_manager_led,
        case when su.cs_role like '%csm%' then true end as is_csm_led,
        case when act.type_name in ('Email', 'Slack/WhatsApp') then true else 0 end as is_low_engagement,
        case when act.type_name not in ('Email', 'Slack/WhatsApp') then true else 0 end as is_high_engagement,
        case when act.type_name in ('Meeting', 'Client Visit', 'Client Business Review', 'Call') then true else 0 end as is_high_touch_activity,
        case
            when is_high_touch_activity and is_director_led and cs.csm_segment like '%L1%' then true
            when is_high_touch_activity and is_manager_led and cs.csm_segment like '%L2%' then true
            when is_high_touch_activity and is_csm_led and cs.csm_segment like '%L3%' then true
        end as is_high_exec_activity,
        case
            when
                is_high_exec_activity
                and row_number() over (
                    partition by cs.account_id
                    order by act.created_at desc
                ) = 1
                then true
        end as is_last_high_exec_activity
    from activities as act
        left join current_onboarding_timeline as onboarding
            on act.success_plan_id = onboarding.success_plan_id
        left join salesforce_users as su
            on act.sf_owner_id = su.user_id
        left join {{ ref('int_csm_segment') }} as cs
            on act.sf_account_id = cs.account_id
),

final as (
    select
        -- IDs
        act.activity_timeline_id,
        act.gong_conversation_key,
        act.sf_creator_id,
        act.sf_last_modifier_id,
        act.gs_creator_id,
        act.activity_id,
        act.gs_owner_id,
        act.sf_owner_id,
        coalesce(act.owner_email, act.email) as owner_email,
        coalesce(act.user_name, act.name) as owner_name,
        act.gs_company_id,
        act.sf_account_id,
        act.external_id,
        cast(act.organization_id as int) as organization_id,

        -- Strings
        act.account_csm_job_title,
        act.notes_plain_text,
        act.type_name,
        act.reporting_category,
        act.source,
        act.notes,
        act.subject,
        act.notes_context,
        act.notes_one_line_description,
        act.success_plan_id,
        act.onboarding_delay_reason,
        act.onboarding_timeline_update_type,
        act.escalation_link,
        onboarding.current_notes_plain_text,
        onboarding.current_onboarding_delay_reason,
        onboarding.current_onboarding_timeline_update_type,
        act.external_participants_enriched,
        act.internal_participants,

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
        act.is_director_led,
        act.is_manager_led,
        act.is_csm_led,
        act.is_low_engagement,
        act.is_high_engagement,
        act.is_high_exec_activity,
        act.is_last_high_exec_activity,
        act.is_conversation_host,
        act.has_scorecard,
        act.avg_scorecard_score,

        -- Numerics
        act.duration_in_mins,

        -- Dates
        act.activity_date,
        act.created_date,
        onboarding.gainsight_latest_activity_date,

        -- Timestamps
        act.activity_at,
        act.created_at,
        act.updated_at,
        act._fivetran_synced

    from activities_enriched as act
        left join current_onboarding_timeline as onboarding
            on act.success_plan_id = onboarding.success_plan_id
)

select *
from final

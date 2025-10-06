view: gainsight_activity_timeline {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.gainsight_activity_timeline
    -- if prod -- analytics.customer_success.gainsight_activity_timeline
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:02/08/24;;
## Updated date:02/08/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: activity_timeline_id {
    group_label: "Activity Timeline Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.activity_timeline_id ;;
    description: "GS unique ID for the Activity Record"
  }

  dimension: activity_id {
    group_label: "Activity Timeline Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}.activity_id ;;
    description: "ID of the Activity Record"
  }

  dimension: conversation_key {
    group_label: "Activity Timeline Dimensions"
    hidden: yes
    type: string
    sql: ${TABLE}.gong_conversation_key ;;
    description: "ID for a gong conversation"
  }

  dimension: organization_id {
    group_label: "Activity Timeline FK"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: sf_owner_id {
    group_label: "Activity Timeline FK"
    type: string
    sql: ${TABLE}.sf_owner_id ;;
    description: "Identifier for a user (Deel employee) in Salesforce"
  }

  dimension: success_plan_id {
    group_label: "Activity Timeline FK"
    type: yesno
    sql: ${TABLE}.success_plan_id ;;
    description: "Identifier for a success plan."
  }

  dimension: source {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.source ;;
    description: "The source from which an Activity is generated: Company/Relationship/CTA/Account Widget/Opportunity Widget"
  }

  dimension: reporting_category {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.reporting_category ;;
    description: "Category of an Activity (Standard or Custom)"
  }

  dimension: type_name {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.type_name ;;
    description: "GS Type entered on the Activity record"
  }

  dimension: owner_email {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.owner_email ;;
    description: "An email of a user who created an Activity"
  }

  dimension: owner_name {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.owner_name ;;
    description: "The name of a user who created an Activity"
  }

  dimension: subject {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.subject ;;
    description: "Subject of an Activity"
  }

  dimension: notes_one_line_description {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.notes_one_line_description ;;
    description: ""
  }

  dimension: notes_plain_text {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.notes_plain_text ;;
    description: "Plain text field to remove special characters from the Activity Notes field"
  }

  dimension: current_notes_plain_text {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.current_notes_plain_text ;;
    description: "Current values for notes plain text."
  }

  dimension: notes_context {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.notes_context ;;
    description: ""
  }

  dimension: onboarding_delay_reason {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.onboarding_delay_reason ;;
    description: "Current value for onboarding delay reason."
  }

  dimension: current_onboarding_delay_reason {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.current_onboarding_delay_reason ;;
    description: ""
  }

  dimension: onboarding_timeline_update_type {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.onboarding_timeline_update_type ;;
    description: ""
  }

  dimension: current_onboarding_timeline_update_type {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.current_onboarding_timeline_update_type ;;
    description: "Current value for onboarding timeline update type."
  }

  dimension: external_participants_enriched {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.external_participants_enriched ;;
    description: "Details of all external participants in the call or meeting, including their email, POC level, and management level."
  }

  dimension: internal_participants {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.internal_participants ;;
    description: "List of emails of internal participants in the call or meeting."
  }

  dimension: escalation_link {
    group_label: "Activity Timeline Dimensions"
    type: string
    sql: ${TABLE}.escalation_link ;;
    description: "JIRA link for the escalation."
    link: {
      label: "Escalation Link"
      url: "{{ value }}"
    }
  }

  dimension: duration_in_mins {
    group_label: "Activity Timeline Dimensions"
    type: number
    sql: ${TABLE}.duration_in_mins ;;
    description: "Minutes the activity lasted."
  }

  dimension: avg_scorecard_score {
    group_label: "Activity Timeline Dimensions"
    type: number
    sql: ${TABLE}.avg_scorecard_score ;;
    description: "Average score from the scorecard."
  }

  dimension: gong_link {
    group_label: "Activity Timeline Dimensions"
    label: "Gong Link"
    type: string
    sql: CASE WHEN ${source} = 'Gong' THEN ${activity_id} ELSE NULL END ;;
    html: "<a href='https://us-16794.app.gong.io/call?id={{ value }}' target='_blank'>
          <img src='https://seekvectorlogo.com/wp-content/uploads/2022/02/gong-io-vector-logo-2022.png'
          alt='Gong' width='20' height='20'/>
          </a>" ;;
  }

  dimension: has_scorecard {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.has_scorecard ;;
    description: "Flag if the conversation has a filled scorecard."
  }

  dimension: is_client_visit_request_approval {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_client_visit_request_approval ;;
    description: "Custom boolean field coming from - ant_client_visit_request_approval_c"
  }

  dimension: is_escalation {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_escalation ;;
    description: "Custom boolean field coming from - ant_escalation_c"
  }

  dimension: is_future_expansion_opp {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_future_expansion_opp ;;
    description: "Custom boolean field coming from - ant_future_expansion_opp_c"
  }

  dimension: is_gp_pitch {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_gp_pitch ;;
    description: "Custom boolean field coming from - ant_gp_pitch_c"
  }

  dimension: is_sent_to_slack {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_sent_to_slack ;;
    description: "Custom boolean field coming from - ant_sent_to_slack_c"
  }

  dimension: has_the_issue_been_escalated {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.has_the_issue_been_escalated ;;
    description: "Custom boolean field coming from - ant_has_the_issue_been_escalated_c"
  }

  dimension: is_issue_raised_in_fast_lane {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_issue_raised_in_fast_lane ;;
    description: "Custom boolean field coming from - ant_issue_raised_in_fast_lane_c"
  }

  dimension: is_addressable {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_addressable ;;
    description: "Custom boolean field coming from - ant_addressable_c"
  }

  dimension: is_prod_ops_feedback_logged {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_prod_ops_feedback_logged ;;
    description: "Custom boolean field coming from - ant_prod_ops_feedback_logged_c"
  }

  dimension: is_approved {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_approved ;;
    description: "Custom boolean field coming from - ant_approved_c"
  }

  dimension: is_integration_live {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_integration_live ;;
    description: "Custom boolean field coming from - ant_integration_live_c"
  }

  dimension: is_declined_qbr_meeting {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_declined_qbr_meeting ;;
    description: "Custom boolean field coming from - ant_declined_qbr_meeting_c"
  }

  dimension: is_submitted_referral {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_submitted_referral ;;
    description: "Custom boolean field coming from - ant_submitted_referral_c"
  }

  dimension: is_decision_maker_attended {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_decision_maker_attended ;;
    description: "Custom boolean field coming from - ant_decision_maker_attended_c"
  }

 dimension: is_director_led {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_director_led ;;
    description: "Is the activity lead by a CS director"
  }

  dimension: is_manager_led {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_manager_led ;;
    description: "Is the activity lead by a CS manager"
  }

  dimension: is_csm_led {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_csm_led ;;
    description: "Is the activity lead by a CSM"
  }

  dimension: is_low_engagement {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_low_engagement ;;
    description: "Is the activity Email or Slack/WhatsApp"
  }

  dimension: is_high_engagement {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_high_engagement ;;
    description: "Is the activity not Email nor Slack/WhatsApp"
  }

  dimension: is_high_exec_activity {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_high_exec_activity ;;
    description: "Flag if the activity was lead by a leader based on segment and role mapping."
  }

  dimension: is_last_high_exec_activity {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_last_high_exec_activity ;;
    description: "Flag for the last high exec activity."
  }

  dimension: is_conversation_host {
    group_label: "Activity Timeline Booleans"
    type: yesno
    sql: ${TABLE}.is_conversation_host ;;
    description: "Flag if the activity was hosted by the sf owner id or if id was just a participant."
  }

  dimension_group: activity {
    group_label: "Activity Timeline Dates"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activity_at ;;
    description: "The timestamp on which an Activity occurs"
  }

  dimension_group: created {
    group_label: "Activity Timeline Dates"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "The timestamp on which an Activity is logged in Gainsight."
  }

  dimension: updated_at {
    group_label: "Activity Timeline Dates"
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp that the Activity record was last updated"
  }

#}

}

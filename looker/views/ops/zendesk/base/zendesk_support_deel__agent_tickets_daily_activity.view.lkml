view: zendesk_support_deel__agent_tickets_daily_activity {
  sql_table_name:
   -- if dev -- dev_analytics.zendesk.zendesk_support_deel__agent_tickets_daily_activity
   -- if prod -- analytics.zendesk.zendesk_support_deel__agent_tickets_daily_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ticket_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.ticket_id ;;
    description: ""
    link: {
      label: "Zendesk Ticket"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
  }

  dimension: agent_user_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.agent_user_id ;;
    description: "Unique ID of the user that is actioning on a ticket eg. breached SLA, solved ticket etc."
  }

  dimension: agent_work_email {
    hidden: yes
    type: string
    sql: ${TABLE}.agent_work_email ;;
    description: ""
  }

  dimension: eod_assigned_agent_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.eod_assigned_agent_id ;;
    description: ""
    hidden: yes
  }

  dimension: eod_group_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.eod_group_id ;;
    description: ""
    hidden: yes
  }

  dimension: ticket_linked_organization_id {
    type: number
    sql: ${TABLE}.ticket_linked_organization_id ;;
    description: ""
    hidden: yes
  }

  dimension: ticket_agent_day_key {
    type: string
    sql: ${TABLE}.ticket_agent_day_key ;;
    description: ""
    hidden: yes
  }

  dimension: eod_status {
    type: string
    sql: ${TABLE}.eod_status ;;
    description: ""
    hidden: yes
  }

  dimension: eod_assigned_agent_name {
    type: string
    sql: ${TABLE}.eod_assigned_agent_name ;;
    description: ""
    hidden: yes
  }

  dimension: eod_group_name {
    label: "Group Name"
    group_label: "Group"
    type: string
    sql: ${TABLE}.eod_group_name ;;
    description: "Name of the group that was assigned to the ticket at the end of the day."
  }

  dimension: eod_group_category {
    label: "Group Category"
    group_label: "Group"
    type: string
    sql: ${TABLE}.eod_group_category ;;
    description: "Group category that was assigned to the ticket at the end of the day."
  }

  dimension: eod_group_subcategory {
    label: "Group Subcategory"
    group_label: "Group"
    type: string
    sql: ${TABLE}.eod_group_subcategory ;;
    description: "Group subcategory that was assigned to the ticket at the end of the day."
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: ""
    hidden: yes
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: ""
    hidden: yes
  }

  dimension: custom_product_team {
    type: string
    sql: ${TABLE}.custom_product_team ;;
    description: ""
    hidden: yes
  }

  dimension_group: reporting_date {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Calendar date"
  }

  dimension: agent_cohort {
    group_label: "Agent"
    type: date
    sql: ${TABLE}.agent_cohort ;;
    description: "Cohort week for the agent, computed as week-truncated employee_start_date (HRIS-based) and only for roles agent/admin."
  }

  dimension: agent_cohort_starting_flag {
    group_label: "Agent"
    type: date
    sql: ${TABLE}.agent_cohort_starting_flag ;;
    description: "Four-week training completion flag for agents/admin, computed as week-truncated employee_start_date + 4 weeks."
  }

  # (Intentionally no derived calculations here; refined layer handles transformations)

  dimension: total_business_seconds_used_to_fulfill_frt_by_agent {
    type: number
    sql: ${TABLE}.total_business_seconds_used_to_fulfill_frt_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: total_business_seconds_used_to_fulfill_nrt_by_agent {
    type: number
    sql: ${TABLE}.total_business_seconds_used_to_fulfill_nrt_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: total_business_seconds_used_to_fulfill_tpt_by_agent {
    type: number
    sql: ${TABLE}.total_business_seconds_used_to_fulfill_tpt_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: total_business_seconds_used_to_fulfill_trt_by_agent {
    type: number
    sql: ${TABLE}.total_business_seconds_used_to_fulfill_trt_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: total_business_seconds_used_to_fulfill_speed_of_answer_by_agent {
    type: number
    sql: ${TABLE}.total_business_seconds_used_to_fulfill_speed_of_answer_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: total_business_seconds_used_to_fulfill_rt_by_agent {
    type: number
    sql: ${TABLE}.total_business_seconds_used_to_fulfill_rt_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: first_reply_time_sla_fulfilled_count_by_agent {
    type: number
    sql: ${TABLE}.first_reply_time_sla_fulfilled_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: next_reply_time_sla_fulfilled_count_by_agent {
    type: number
    sql: ${TABLE}.next_reply_time_sla_fulfilled_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: requester_wait_time_sla_fulfilled_count_by_agent {
    type: number
    sql: ${TABLE}.requester_wait_time_sla_fulfilled_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: resolution_time_sla_fulfilled_count_by_agent {
    type: number
    sql: ${TABLE}.resolution_time_sla_fulfilled_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: reply_time_breach_count_by_agent {
    type: number
    sql: ${TABLE}.reply_time_breach_count_by_agent-- ;;
    description: ""
    hidden: yes
  }

  dimension: first_reply_breach_count_by_agent {
    type: number
    sql: ${TABLE}.first_reply_breach_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: next_reply_breach_count_by_agent {
    type: number
    sql: ${TABLE}.next_reply_breach_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: periodic_update_time_breach_count_by_agent {
    type: number
    sql: ${TABLE}.periodic_update_time_breach_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: requester_wait_time_breach_count_by_agent {
    type: number
    sql: ${TABLE}.requester_wait_time_breach_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: resolution_time_breach_count_by_agent {
    type: number
    sql: ${TABLE}.resolution_time_breach_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: first_reply_time_instances_by_agent {
    type: number
    sql: ${TABLE}.first_reply_time_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: next_reply_time_instances_by_agent {
    type: number
    sql: ${TABLE}.next_reply_time_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: periodic_update_time_instances_by_agent {
    type: number
    sql: ${TABLE}.periodic_update_time_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: first_reply_time_fulfilled_metric_instances_by_agent {
    type: number
    sql: ${TABLE}.first_reply_time_fulfilled_metric_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: next_reply_time_fulfilled_metric_instances_by_agent {
    type: number
    sql: ${TABLE}.next_reply_time_fulfilled_metric_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: resolution_time_fulfilled_metric_instances_by_agent {
    type: number
    sql: ${TABLE}.resolution_time_fulfilled_metric_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: requester_wait_time_fulfilled_metric_instances_by_agent {
    type: number
    sql: ${TABLE}.requester_wait_time_fulfilled_metric_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: speed_of_answer_fulfilled_metric_instances_by_agent {
    type: number
    sql: ${TABLE}.speed_of_answer_fulfilled_metric_instances_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: first_reply_time_sla_breached_fulfillment_count_by_agent {
    type: number
    sql: ${TABLE}.first_reply_time_sla_breached_fulfillment_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: next_reply_time_sla_breached_fulfillment_count_by_agent {
    type: number
    sql: ${TABLE}.next_reply_time_sla_breached_fulfillment_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: requester_wait_time_sla_breached_fulfillment_count_by_agent {
    type: number
    sql: ${TABLE}.requester_wait_time_sla_breached_fulfillment_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: resolution_time_sla_breached_fulfillment_count_by_agent {
    type: number
    sql: ${TABLE}.resolution_time_sla_breached_fulfillment_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: first_reply_breach_unfulfilled_eod_count_by_agent {
    type: number
    sql: ${TABLE}.first_reply_breach_unfulfilled_eod_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: next_reply_breach_unfulfilled_eod_count_by_agent {
    type: number
    sql: ${TABLE}.next_reply_breach_unfulfilled_eod_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: requester_wait_time_breach_unfulfilled_eod_count_by_agent {
    type: number
    sql: ${TABLE}.requester_wait_time_breach_unfulfilled_eod_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: resolution_time_breach_unfulfilled_eod_count_by_agent {
    type: number
    sql: ${TABLE}.resolution_time_breach_unfulfilled_eod_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: times_solved_by_agent {
    type: number
    sql: ${TABLE}.times_solved_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: times_assigned_to_agent {
    type: number
    sql: ${TABLE}.times_assigned_to_agent ;;
    description: ""
    hidden: yes
  }

  dimension: times_handled_by_agent {
    type: number
    sql: ${TABLE}.times_handled_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: productivity_actions_by_agent {
    type: number
    sql: ${TABLE}.productivity_actions_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: public_comment_count_by_agent {
    type: number
    sql: ${TABLE}.public_comment_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: internal_comment_count_by_agent {
    type: number
    sql: ${TABLE}.internal_comment_count_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: ticket_csat_score_for_agent {
    type: number
    sql: ${TABLE}.ticket_csat_score_for_agent ;;
    description: ""
    hidden: yes
  }

  dimension: ticket_aisat_score_for_agent {
    type: number
    sql: ${TABLE}.ticket_aisat_score_for_agent ;;
    description: ""
    hidden: yes
  }

  dimension: agent_qa_score {
    type: string
    sql: ${TABLE}.agent_qa_score ;;
    description: ""
    hidden: yes
  }

  dimension: escalations_to_zd_by_agent {
    type: number
    sql: ${TABLE}.escalations_to_zd_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: escalations_to_jira_by_agent {
    type: number
    sql: ${TABLE}.escalations_to_jira_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: escalations_by_agent {
    type: number
    sql: ${TABLE}.escalations_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: incorrect_escalations_to_zd_by_agent {
    type: number
    sql: ${TABLE}.incorrect_escalations_to_zd_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: incorrect_escalations_to_jira_by_agent {
    type: number
    sql: ${TABLE}.incorrect_escalations_to_jira_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: incorrect_escalations_by_agent {
    type: number
    sql: ${TABLE}.incorrect_escalations_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: ih_requests_by_agent {
    type: number
    sql: ${TABLE}.ih_requests_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: assistance_ih_requests_by_agent {
    type: number
    sql: ${TABLE}.assistance_ih_requests_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: reassignment_ih_requests_by_agent {
    type: number
    sql: ${TABLE}.reassignment_ih_requests_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: was_first_solved_by_agent {
    type: yesno
    sql: ${TABLE}.was_first_solved_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: was_finally_solved_by_agent {
    type: yesno
    sql: ${TABLE}.was_finally_solved_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: was_first_escalated_by_agent {
    type: yesno
    sql: ${TABLE}.was_first_escalated_by_agent ;;
    description: ""
    hidden: yes
  }

  dimension: has_qa {
    type: yesno
    sql: ${TABLE}.has_qa ;;
    description: ""
    hidden: yes
  }

  dimension: has_csat {
    type: yesno
    sql: ${TABLE}.has_csat ;;
    description: ""
    hidden: yes
  }

  dimension: has_positive_csat {
    type: yesno
    sql: ${TABLE}.has_positive_csat ;;
    description: ""
    hidden: yes
  }

  dimension: has_neutral_csat {
    type: yesno
    sql: ${TABLE}.has_positive_csat ;;
    description: ""
    hidden: yes
  }

  dimension: has_negative_csat {
    type: yesno
    sql: ${TABLE}.has_positive_csat ;;
    description: ""
    hidden: yes
  }

  dimension: has_aisat {
    type: yesno
    sql: ${TABLE}.has_aisat ;;
    description: ""
    hidden: yes
  }

  dimension: has_positive_aisat {
    type: yesno
    sql: ${TABLE}.has_positive_aisat ;;
    description: ""
    hidden: yes
  }

  dimension: has_neutral_aisat {
    type: yesno
    sql: ${TABLE}.has_neutral_aisat ;;
    description: ""
    hidden: yes
  }

  dimension: has_negative_aisat {
    type: yesno
    sql: ${TABLE}.has_negative_aisat ;;
    description: ""
    hidden: yes
  }

  dimension: is_qa_passed {
    type: yesno
    sql: ${TABLE}.is_qa_passed ;;
    description: ""
    hidden: yes
  }

  dimension: is_agent_assigned {
    type: yesno
    sql: ${TABLE}.is_agent_assigned ;;
    description: ""
    hidden: yes
  }

#}

}

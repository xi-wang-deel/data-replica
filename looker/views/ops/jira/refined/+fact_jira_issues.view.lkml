include: "../base/fact_jira_issues.view.lkml"

view: +fact_jira_issues {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
#}

##################
#------SETS------#
##################

#{

  set: csdev_detail {
    fields: [jira_issue_link, created_at_date, times_reopened, status_name,status_category, priority,issue_category,team_handling, assignee_name,issue_type, project_name, issue_summary ]

  }


  set: reopen_detail {
    fields: [jira_issue_link, created_at_date,issue_reopened, times_reopened, status_name,status_category, priority,issue_category,team_handling, assignee_name,issue_type, project_name, issue_summary ]

  }


  set: issue_detail {
    fields: [jira_issue_link, issue_summary, ops_service_help_desk_subgroup, issue_type, status_name, status_category, priority, issue_category, team_handling, assignee_name, project_name, created_at_time, first_assigned_at_time, resolved_at_time, avg_hours_to_response_from_new, avg_hours_to_resolve_from_first_response_excl_escalations, avg_hours_to_resolve_from_new_excl_escalations, oshd_number_of_escalated_tickets, oshd_duration_hours_of_escalated_tickets, avg_number_of_comments]
  }

  set: ea_redlining_detail {
    fields: [jira_issue_link, issue_summary, ops_service_help_desk_subgroup, issue_type, status_name, assignee_name, project_name, reporter_name, reporter_groups, created_at_time, contract_organization.company_name, contract_organization.csm]
  }

  set: hrx_daily_tasks_details {
    fields: [
      fact_jira_issues.issue_key,
      fact_jira_issues.jira_issue_link,
      fact_jira_issues.assignee_name,
      fact_jira_issues.employment_country,
      fact_jira_issues.issue_type,
      fact_jira_issues.sla_starting_timer_raw,
      fact_jira_issues.resolved_at_raw,
      fact_jira_issues.sla_starting_timer_raw,
      fact_jira_issues.days_since_last_update,
      fact_jira_issues.number_of_comments,
      jira_status_duration.total_hours_processing_by_ex,
      jira_status_duration.total_business_hours_processing_by_ex
    ]
  }

  set: gsc_tasks_transfer_details {
    fields: [
      jira_issue_link,
      employment_country,
      issue_type,
      issue_summary,
      status_name,
      assignee_name,
      reporter_name,
      customfield_17710_requested_date_gsc_to_fill_in_date,
      customfield_17711_launched_date_gsc_to_fill_in_date,
      customfield_11319_gsc_estimate_volumes_per_week_month,
      customfield_14746_gsc_total_time_saved_in_hours_per_month
    ]
  }

  set: issues_view_pure_set {
    fields: [created_at_raw,created_at_date, sla_starting_timer_raw, first_response_time_raw , first_assigned_at_raw , resolved_at_raw , due_date_raw , project_key, jira_issue_link , jira_epic_link, issue_key, project_name, label_tag, priority, priority_order, project_category, status_category, status_sop_category, epic_name, epic_key, top_epic_name, top_epic_key, top_epic_issue_id, epic_issue_id, team_handling, team_handling_group, status_name, issue_type, resolution, assignee_name, assignee_email, lead_name, project_name, issue_type_is_task, issue_type_is_bug, issue_type_is_task_subtask, issue_category, issue_description, issue_summary, bug_discovered_on, has_code_changes, was_escalated, story_points, times_reopened, is_reopened, issue_reopened, is_cs_dev_bug, hours_to_resolution, client_name_requester, legal_request_type, days_open, assigned_region_legal, created_date_category, sla_starting_timer_category, contractor_email, ops_service_help_desk_subgroup, team_owning_the_request, number_of_total_assignees, number_of_comments, oshd_number_of_escalated_tickets, oshd_duration_min_of_escalated_tickets , oshd_duration_hours_of_escalated_tickets, last_comment_date_raw, last_field_update_date_raw, oshd_tier, oshd_subcategory, oshd_request_type2, oshd_gap_type, oshd_is_bug, fintech_and_connectivity_team, fintech_and_connectivity_oshd_tier, incorrectly_requested, is_incorrectly_requested, corresponding_type_of_this_request, decline_reason, assignees, reporter_name, reporter_groups, employment_country, withdrawal_provider, eor_main_category, withdrawal_currency, what_is_lacking_escalation_reason, what_is_lacking_author_name, what_type_of_access_is_required, what_type_of_access_is_required_author_name, reasons_for_handover, reasons_for_handover_author_name, payroll_product_area, global_payroll_area, does_the_fix_require_deployment, label_was_escalated_to_engineering, label_was_escalated_to_fintechops, label_was_escalated_to_techops, contractor_name, amount_to_be_refunded, deel_user_profile_id, admin_link_to_the_profile, product_line_assignment, payroll_month, was_this_false_alarm, zd_escalator,zd_escalator_team, zd_escalator_pod, zd_escalator_age, current_release_date, release_pm, product_ops, release_tier, gtm_product_team, release_type, gtm_item, financial_implications, caused_by_issue_financial_implications, gtm_stakeholders, caused_by_issue_ids, caused_by_issue_keys, caused_by_issue_statuses, ea_redlines, customer_tier, redlining_type, ea_redlining_organization_id, ea_redlining_contract_oid,admin_contract_link, contract_oid, issue_domain, is_l3_escalated, gtm_issue_link, all_countries, is_customer_request, is_coreops_sla_response_breached,is_coreops_sla_resolution_breached,is_any_coreops_sla_breached, is_this_for_eor_or_gp, escalation_onhold_on_other_team, sla_target_end_raw,is_resolved_before_target_end, onhold_on_other_team,was_ever_onhold_on_3rd_party,was_ever_on_3rd_party_enquiry_status, form_name, ticket_size, manual_redlines_ea_change_required, off_platform_redlining_level,l2_and_l3_main_or_sub_category, sop_team, sop_escalate_to,cxaa_request_type, cxaa_root_cause, cxaa_root_cause_comment,count_linked_hoesd_issues, has_linked_hoesd_issues
      ,gm_contract_id, gm_country, gm_visa_type_array, gm_internal_visa,gm_visa_issuance_date_raw, gm_visa_expiration_date_raw,gm_pa_fee_invoice_issued_date_raw,gm_dep_fee_invoice_issued_date_raw, gm_doc_fee_invoice_issued_date_raw,gm_cancellation_fee_invoice_issued_date_raw,days_gm_days_until_visa_expiration, rr_department, rr_what_kind_of_op_risk, rr_data_breach_has_occured , rr_kind_of_third_party_risk, rr_kind_of_tech_risk, rr_kind_of_data_risk,rr_kind_of_regulotaroy_risk, rr_kind_of_data_breach,rr_description_of_impact, rr_usd_amount_financial_impact,rr_number_of_users_affected, rr_impact_type, rr_risk_severity , rr_risk_probability, rr_actions_taken_to_remedy, rr_describe_actions_taken,rr_describe_planned_actions, rr_final_risk_event_score,rr_risk_manager_name, rr_risk_owner_name, rr_mass_terminations, rr_risk_type, rr_product_area, rr_team, rr_slack_channel, rr_due_date, pf_client,pf_client_admin_link, pf_client_tier, pf_client_arr, pf_churn_risk_score,pf_churn_risk_justification, pf_description, pf_desired_solution,pf_csm_priority_score, pf_csm_priority_justification, pf_product_vertical, pf_business_unit, pf_feature_location, pf_possible_disadvantages, pf_jira_zd_link,pf_growth_opp, pf_due_date_raw, pf_timestamp_raw, pf_product_category, pf_reporter_team, pf_status_grouping, opsf_business_unit, opsf_churn_risk_score, opsf_type_of_issue, opsf_issue_manager, opsf_issue_owner, opsf_program, opsf_simplesat_id , opsf_nps_issue_type, opsf_nps_score, opsf_nps_status, opsf_nps_user_comment,psd_payroll_root_cause, psd_initial_ticket_quality,psd_quality_label_reason, days_time_since_created ,custom_cx_level_category, days_time_since_assigned, status_category_modified,created_month_half, is_resolved_before_due_date, is_resolved_before_or_on_due_date, hrx_daily_tasks_category, total_story_points, count_is_any_coreops_sla_breached,count_is_coreops_sla_response_breached, count_is_coreops_sla_resolution_breached, count_and_percentage_hovering, number_of_open_issues, number_of_closed_issues, distinct_issues , count_l3_escalated,count, cxaa_system, cxaa_size_workload, sum_size_workload, opsf_nps_first_call_result, opsf_nps_first_email_result, opsf_nps_second_call_result, opsf_nps_issue_type, opsf_nps_user_turned_promoter, status_category, opsf_churn_risk_score, opsf_client_name, deel_payroll_product_line,
      assignee_direct_manager_email, reporter_direct_manager_email, days_since_last_update
    ]
  }

  set: product_feature_set {
    fields: [
      gtm_product_feature,
      product_feature_product_team,
      product_feature_product_vertical,
      product_feature_product_manager,
      product_feature_product_head,
      product_feature_product_director,
      product_feature_engineering_manager,
      product_feature_engineering_director
    ]
  }

#}


#######################
#------PARAMETERS-----#
#######################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations (Date, Week, Month, etc)"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  parameter: created_at_or_resolved_at_picker {
    label: "Parameter Picker: Created at or Resolved at"
    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations (Created at, Resolved at, etc)"
    type: string
    allowed_value: { value: "Created at" }
    allowed_value: { value: "Resolved at" }
    default_value: "Created at"
  }

  dimension: dynamic_timeframe_created {
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the moment the SLA timer was triggered ( Considers latest Creation/Reopening Date)"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${sla_starting_timer_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${sla_starting_timer_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${sla_starting_timer_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${sla_starting_timer_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_resolved {
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the moment the issue was resolved"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${resolved_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${resolved_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${resolved_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${resolved_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_firt_assigned {
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the first time the issue was ever assigned"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${first_assigned_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${first_assigned_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${first_assigned_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${first_assigned_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_ticket_created {
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the issue created date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_gtm_released {
    type: string
    group_label: "GTM"
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the GTM Release date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${latest_release_date_group_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${latest_release_date_group_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${latest_release_date_group_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${latest_release_date_group_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_ticket_created_or_resolved {
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the issue created date or resolved date by different timeframe aggregations"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${created_at_quarter})
    WHEN {% parameter timeframe_picker %} = 'Date' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_csat_submitted {
    type: string
    label: "Dynamic Timeframe Satisfaction (CSAT) Submitted"
    group_label: "Satisfaction (CSAT)"
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the CSAT Submission date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${customfield_10090_satisfaction_rating_date_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${customfield_10090_satisfaction_rating_date_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${customfield_10090_satisfaction_rating_date_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${customfield_10090_satisfaction_rating_date_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_escalated_at {
    type: string
    label: "Dynamic Timeframe Escalated At"
    group_label: "Escalations"
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the Escalation date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${was_escalated_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${was_escalated_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${was_escalated_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${was_escalated_at_quarter})
    END ;;
  }



#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  # Dummy fields added so that a single dashboard can be used to filter by 3 different user types
  dimension: reporter_dummy1 {
    type: string
    hidden:  yes
    sql: ${reporter_name} ;;
    description: "A hidden dimension duplicating the 'reporter' field, used internally for specific calculations or custom logic."
  }

  dimension: reporter_dummy2 {
    type: string
    hidden:  yes
    sql: ${reporter_name} ;;
    description: "A hidden dimension duplicating the 'reporter' field, used internally for specific calculations or custom logic."
  }

  dimension: sample_trigger {
    sql: random() ;;
    description: "A dimension generating a random value, used as a trigger for certain LookML features or tests."

  }

  # ----------------------------------------
  # ----------------------------------------


  dimension: jira_issue_link {
    type: string
    sql: ${TABLE}.issue_key  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View in Jira"
    description: "JIRA Issue Hyperlink"
  }

  dimension: jira_epic_link {
    type: string
    sql: ${TABLE}.epic_key  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View EPIC in Jira"
    description: "JIRA Epic Hyperlink"
  }

    dimension: jira_top_epic_link {
    type: string
    sql: ${TABLE}.top_epic_key  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View TOP EPIC in Jira"
    description: "JIRA Top Epic Hyperlink"
  }

  dimension: label_tag {
    type: string
    sql: array_to_string(${TABLE}.labels_array, ', ') ;;
    description: "Labels/Tags inserted into the Issue"
  }

  dimension: label_it_issue_type {
    label: "IT Issue Type Label"
    type: string
    sql: iff(contains(${label_tag}, 'NewEP'),'NewEP', iff(contains(${label_tag}, 'UpdateEP'),'UpdateEP', null)) ;;
    description: "Custom Field to create Categories based on IT Issue Type Label tag"
  }

  dimension: label_it_issue_size {
    label: "IT Issue Size Label"
    type: string
    sql: iff(contains(${label_tag}, 'SmallCR'),'SmallCR', iff(contains(${label_tag}, 'mediumCR'),'mediumCR', iff(contains(${label_tag}, 'LargeCR'),'LargeCR', null))) ;;
    description: "Custom Field to create Categories based on  IT Issue Size Label tag"
  }

  dimension: assignee_email {
    group_label: "Assignee"
    type: string
    sql: substring(${TABLE}.assignee_email, 0, position('@' in ${TABLE}.assignee_email) - 1) || '@deel.com' ;;
    description: "Assignee Email."
  }

  dimension: issue_type_is_task {
    type: yesno
    sql: ${TABLE}.issue_type = 'Task' ;;
    description: "Filters Issue of Type equal to Task."
  }

  dimension: issue_type_is_bug {
    type: yesno
    sql: ${TABLE}.issue_type = 'Bug' ;;
    description: "Filters Issue of Type equal to Bug"
  }

  dimension: issue_type_is_task_subtask {
    type: yesno
    sql: ${TABLE}.issue_type in ('Task', 'Subtask');;
    description: "Filters Issue of Type equal to Task/Subtask."
  }

  dimension: has_code_changes {
    type: yesno
    sql: ${TABLE}.has_code_changes = 1   ;;
    description: "Is true if Issue has any pull request linked in Jira"
  }

  dimension: was_escalated {
    type: yesno
    sql: ${TABLE}.was_escalated = 'Escalated'   ;;
    description: "Is true if issue had Escalated status in Jira"
  }

  dimension: is_reopened {
    type: yesno
    sql: ${TABLE}.times_reopened > 0  ;;
    description: "Is true if issues were reopened"
  }

  dimension: issue_reopened {
    type: string
    sql: case when ${is_reopened} = 'Yes' then TRUE end   ;;
    description: "Indicates if issues were reopened"
  }

  dimension: is_cs_dev_bug {
    type: yesno
    sql: ${TABLE}.production_bug in ('CS Production Bug')   ;;
    description: "Is true for issues_type = 'Bug', with Code Changes/PR in Github and assigned to CS-Dev"
  }

  dimension: user_is_dev {
    type: yesno
    sql: ${TABLE}.is_user_group_dev ;;
    description: "Is true if user is from dev group"
  }

  dimension: oshd_duration_hours_of_escalated_tickets {
    type: number
    sql: coalesce(${TABLE}.oshd_duration_min_of_escalated_tickets,0)/60 ;;
    description: "How much time did it take to resolve escalated issues (in hours)?"
  }

  dimension: is_incorrectly_requested {
    label: "Incorrectly Requested (Yes/No)"
    type: yesno
    sql: ${corresponding_type_of_this_request} in ('Incorrectly Requested')   ;;
    description: "When ticket is declined, and should have been requested to another team is True"
  }

  dimension: team_handling {
    type: string
    sql: coalesce(${TABLE}.oshd_team_handling,${TABLE}.team_handling) ;;
    description: "Team Handling the Request"
  }

  dimension: team_handling_group {
    type: string
    sql: case
          when ${team_handling} in ('Contract Team', 'Contracts Extra Team', 'EOR Team', 'Global Payroll', 'Growth Team', 'HRIS Team', 'Infra', 'Integrations Team', 'Onboarding Team', 'Platform Team', 'Payments Team', 'Payroll Team', 'Sorted Team', 'Payments Engineering Team') then 'Engineering'
          when ${team_handling} in ('Technical Operations', 'Technical Operations Team') then 'Technical Operations'
          else 'Group Undefined'
        end
    ;;
    description: "Team group handling the request"
  }

  dimension: was_declined {
    label: "Was Declined?"
    type: yesno
    sql: ${TABLE}.resolution = 'Declined';;
    description: "Is true When ticket labeled as declined"
  }

  dimension: release_date_change {
    label: "Change in release date - days"
    group_label: "GTM"
    type: number
    sql: datediff(day,${latest_release_date_group_date},${first_release_date_date});;
    description: "GTM Changed Release Date - Latest Date between original release & Latest"
  }

  dimension: epic_completion_time {
    type: number
    label: "Epic Completion Time - hours"
    sql: datediff(hour,${epic_child_earliest_start_date_date},${epic_child_latest_end_date_date});;
    description: "Time it takes from the first issue being picked by the team until the last issue is closed for an epic"
  }

  dimension: release_type {
    label: "Release Type List"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.release_type ;;
    description: "GTM Release Type"
  }

  dimension: gtm_stakeholders {
    label: "Stakeholders List"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.stakeholders ;;
    description: "GTM Stakeholders"
  }

  dimension: gtm_issue_link {
    type: string
    group_label: "GTM"
    sql: array_to_string(${TABLE}.caused_by_issue_keys, ', ')  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View GTM project issue in Jira"
    description: "View GTM project issue in Jira"
  }

  dimension_group: latest_release_date_group{
    type: time
    datatype: datetime
    label: "Latest Release"
    group_label: "GTM"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    sql: ${current_release_date}::date;;
    description: "GTM Latest Release Date - JIRA Project Customfield"
  }

  dimension: current_release_quarter {
    label: "Release Quarter"
    group_label: "GTM"
    type: string
    sql: extract(year from ${current_release_date}::date) || ' Q' || extract(quarter from ${current_release_date}::date);;
    description: "GTM quarter when the feature was released, based on the current release date.
    - Source: Current Release Date - JIRA Project Customfield
    - Business Owner: isabel.rojas@deel.com"
  }

  dimension: days_since_release {
    label: "Days since Release"
    group_label: "GTM"
    type: number
    sql: datediff(day,${current_release_date}, current_date());;
    description: "Number of days passed since the feature release date up until the current date
    - Source: Current Release Date - JIRA Project Customfield
    - Business Owner: isabel.rojas@deel.com"
  }

  dimension: is_resolved_before_target_end  {
    type: yesno
    sql:  case
      when ${resolved_at_raw} < (${sla_target_end_raw} + interval '1 day') then true end;;
    description: " Is true if Issue is resolved before SLA Target End Customfield"
  }

  dimension_group: gm_days_until_visa_expiration {
    type: duration
    label: "Days until visa expiration"
    group_label: "Global Mobility"
    intervals: [day]
    sql_start: CURRENT_TIMESTAMP::TIMESTAMP ;;
    sql_end: ${gm_visa_expiration_date_date};;
    description: "Days until visa expiry"
  }

  dimension: rr_final_risk_event_score {
    type: string
    label: "Final Risk Event Score"
    group_label: "Risk Reporting"
    sql: case
            when ${TABLE}.rr_final_risk_event_score = 'Major' then '1.Major'
            when ${TABLE}.rr_final_risk_event_score = 'Significant' then '2.Significant'
            when ${TABLE}.rr_final_risk_event_score = 'Minor' then '3.Minor'
        end;;
    description: "Custom Risk Reporting Project Risk ordered Event Score (customfield_12408)"
  }

  dimension: rr_days_open{
    type: number
    label: "Days Open"
    group_label: "Risk Reporting"
    sql: datediff('day', ${created_at_date}, coalesce(${resolved_at_date}, current_date())) ;;
    description: "Custom Risk Reporting Project Risk days open, from created date to resolved date or current date if still open."
  }

  measure: average_rr_days_open {
    label: "Avg Days Open"
    group_label: "Risk Reporting"
    type: average
    sql: datediff('day', ${created_at_date}, coalesce(${resolved_at_date}, current_date())) ;;
    value_format: "0"
    html: {{ rendered_value }} ({{ count._rendered_value }}<img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16>);;
    drill_fields: [jira_issue_link, rr_team, created_at_date, rr_days_open, assignee_email, rr_risk_manager_name, rr_risk_owner_name, reporter_email, reporter_department]
    description: "Average number of days risks have been open."
  }

  dimension: days_open_bucket {
    type: string
    label: "Days Open Bucket"
    group_label: "Risk Reporting"
    sql:
    CASE
      WHEN ${rr_days_open} = 1 THEN '01 - 1'
      WHEN ${rr_days_open} = 2 THEN '02 - 2'
      WHEN ${rr_days_open} = 3 THEN '03 - 3'
      WHEN ${rr_days_open} = 4 THEN '04 - 4'
      WHEN ${rr_days_open} = 5 THEN '05 - 5'
      WHEN ${rr_days_open} = 6 THEN '06 - 6'
      WHEN ${rr_days_open} = 7 THEN '07 - 7'
      WHEN ${rr_days_open} = 8 THEN '08 - 8'
      WHEN ${rr_days_open} = 9 THEN '09 - 9'
      WHEN ${rr_days_open} = 10 THEN '10 - 10'
      WHEN ${rr_days_open} > 10 AND ${rr_days_open} <= 15 THEN '11 - 10–15'
      WHEN ${rr_days_open} > 15 AND ${rr_days_open} <= 20 THEN '12 - 15–20'
      WHEN ${rr_days_open} > 20 AND ${rr_days_open} <= 30 THEN '13 - 20–30'
      WHEN ${rr_days_open} > 30 AND ${rr_days_open} <= 60 THEN '14 - 30–60'
      WHEN ${rr_days_open} > 60 AND ${rr_days_open} <= 90 THEN '15 - 60–90'
      WHEN ${rr_days_open} > 90 THEN '16 - 90+'
      ELSE '00 - Unknown'
    END
  ;;
    description: "Buckets for the Days Open scatter chart, prefixed for sorting."
  }

  dimension: status_sop_category {
    type: string
    sql:
        case
            when ${status_name} in ('New', 'In Progress') then 'In Progress'
            when ${status_name} in ('Pending Another Team', 'Pending External Party') then 'Another Team'
            when ${status_name} in ('Pending Requestor', 'Pending Customer') then 'Pending Requestor/Client'
            end ;;
    description: "Custom Categorues for SOP: In Progress (New + In progress), Another Team (Pending Another Team + Pending External Party), Pending Requestor/Client ( Pending Requestor + Pending Customer) ."
  }

  dimension: pf_status_grouping {
    type: string
    label: "Status Grouping"
    group_label: "Product Feedback"
    sql: case
                  when ${status_name} in ('Open', 'Incorrect vertical') then '1 - Open'
                  when ${status_name} in ('Initial review', 'Review by PM', 'Getting more info from reporter', 'Scoping with the team') then '2 - Review in progress'
                  when ${status_name} in ('This / next sprint') then '3 - Coming out this/next sprint'
                  when ${status_name} in ('On the roadmap', 'Recorded for future', 'Parked', 'Alternative solution') then '4 - Reviewed & added to the roadmap'
                  when ${status_name} in ('Complete') then '5 - Completed'
                  when ${status_name} in ('Declined') then '6 - Declined'
              end;;
    description: "Custom Status Grouping Categories"
  }

  dimension: cxaa_size_workload {
    type: string
    label: "Size Workload"
    group_label: "Automations Team"
    sql: case
                  when ${ticket_size} in ('XS') then '1'
                  when ${ticket_size} in ('S') then '2'
                  when ${ticket_size} in ('M') then '4'
                  when ${ticket_size} in ('L') then '8'
              end;;
    description: "CXAA Project Custom Workload Mapping (XS = 1, S = 2, M = 4, L = 8)"
  }

  dimension: cxaa_size_order {
    type: string
    label: "Size Order"
    group_label: "Automations Team"
    sql: case
                  when ${ticket_size} in ('XS') then '1- XS'
                  when ${ticket_size} in ('S') then '2- S'
                  when ${ticket_size} in ('M') then '3- M'
                  when ${ticket_size} in ('L') then '4- L'
                  when ${ticket_size} in ('XL') then '5- XL'
              end;;
    description: "CXAA Project Custom Workload Mapping (XS = 1, S = 2, M = 3, L = 4, XL = 5)"
  }

  dimension_group: time_from_created_to_escalated {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_at_raw} ;;
    sql_end: ${was_escalated_at_raw};;
    description: "Total Time from ticket was created to escalated"
  }

  dimension_group: time_since_created {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_at_raw} ;;
    sql_end: CURRENT_TIMESTAMP::TIMESTAMP;;
    description: "Total Time since ticket was created until now"
  }

  dimension: time_saved_by_automation {
    type: number
    label: "Time Saved by Automation"
    group_label: "Automations Project"
    sql: ${customfield_18152_time_required_before_automation} - ${customfield_18153_time_required_after_automation} ;;
    description: "Represents the time saved due to automation by subtracting the time required after automation from the time required before automation."
  }

  measure: total_time_saved_by_automation {
    type: sum
    label: "Total Time Saved by Automation"
    group_label: "Automations Project"
    sql: ${time_saved_by_automation} ;;
    description: "Sum of all time saved due to automation."
  }

  dimension_group: time_from_prospect_confirmed_to_resolved {
    type: duration
    label: "Propect Confirmed to Ticket Resolved"
    group_label: "GSC"
    intervals: [minute,hour,day]
    sql_start: ${gsc_peo_prospect_confirmation_date} ;;
    sql_end: ${resolved_at_time} ;;
    description: "Total Time since the prospect confirmed until the ticket was resolved"
  }

  dimension: gsc_client_name {
    type: string
    label: "Client Name"
    group_label: "GSC"
    sql: ${opsf_client_name};;
    description: "POST & GSC Project: Client Name  -
    Source: JIRA customfield_10577 -
    Business Owner: Jaafar Al Tell"
  }

  dimension_group: time_from_created_to_compliance_release_date {
    type: duration
    intervals: [day]
    sql_start: ${created_at_date} ;;
    sql_end: ${ec_compliance_release_date};;
    description: "Total Time from ticket was created to 'Compliance Release Date' Status
    COMPSD Service Desk -
    Source: JIRA  - customfield_14335 -
    Business Owner: samuel.james@deel.com"
  }

  dimension_group: time_from_opened_to_resolved {
    type: duration
    label: "Time from Opened to Ticket Resolved"
    intervals: [minute,hour,day]
    sql_start: ${sla_starting_timer_raw} ;;
    sql_end: ${resolved_at_raw} ;;
    description: "Total Time since the ticket was last reopened (or created) until the ticket was resolved"
  }

  dimension_group: time_to_first_response {
    type: duration
    label: "Time from Opened to Ticket First Response"
    intervals: [minute,hour,day]
    sql_start: ${sla_starting_timer_raw} ;;
    sql_end: ${first_response_time_raw} ;;
    description: "Total Time since the ticket was last reopened (or created) until the first response on the ticket"
  }

  dimension_group: time_from_first_response_to_resolved {
    type: duration
    label: "Time from First Response to Ticket Resolved"
    intervals: [minute,hour,day]
    sql_start: ${first_response_time_raw} ;;
    sql_end: ${resolved_at_raw} ;;
    description: "Total Time since the first response until the ticket was resolved"
  }

  dimension: custom_cx_level_category {
    label: "CX Level Category"
    type: string
    sql: case
          when ${team_handling} in ('Technical Operations', 'Technical Operations Team', 'Fintech Customer Operations Team') then 'L2'
          else 'L3'
        end
    ;;
    description: "Custom CX Current SOP Level for JIRA issues"
  }

  dimension_group: time_since_assigned {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_at_raw} ;;
    sql_end: CURRENT_TIMESTAMP::TIMESTAMP;;
    description: "Time since ticket was created"
  }

  dimension: status_category_modified {
    type: string
    sql: case
          when ${status_name} = 'Ops Queue' then 'B) In Progress'
          when ${status_name} = 'Pre-Onboarding' then 'B) In Progress'
          when ${status_name} = 'Service OPs reviewing' then 'B) In Progress'
          when ${status_name} = 'Updating Fields' then 'B) In Progress'
          when ${status_category} = 'To Do' then 'A) To Do'
          when ${status_category} = 'In Progress' then 'B) In Progress'
          when ${status_category} = 'Done' then 'C) Done'
          else ${status_category}
        end;;
    description: "Status category field modified in order to be used in Looker dashboards. A) To Do, B) In Progress, C) Done"
    html: {% if value == 'A) To Do' %}
          <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == 'B) In Progress' %}
          <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == 'C) Done' %}
          <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
          <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %}
          ;;
  }


  dimension: sla_calculation_time_to_resolution {
    type: string
    label: "SLA Time to Resolution"
    sql: case
          when  (${project_key} = 'CD' AND ${issue_category} = 'Mass Update' and ${days_time_since_created} > 4)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Urgent' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 4)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'High' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 12)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Medium' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 60)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Low' AND ${issue_category} <> 'Mass Update' AND ${days_time_since_created} > 7)
                then 'Outside SLA'
          when  (${project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to resolution','Time to Resolution - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          when  (${project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'No' AND ${jira_slas.sla_name} in ('Time to resolution','Time to Resolution - Ticket re-opened - SLA restarted'))
                then 'Inside SLA'
          --else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA"
  }

  dimension: sla_calculation_frt {
    type: string
    label: "SLA First Response"
    sql: case
          when  (${project_key} = 'CD' AND ${issue_category} = 'Mass Update' and ${days_time_since_created} > 4)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Urgent' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 4)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'High' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 12)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Medium' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 60)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Low' AND ${issue_category} <> 'Mass Update' AND ${days_time_since_created} > 7)
                then 'Outside SLA'
          when  (${project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to first response','Time to response - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          when  (${project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'No' AND ${jira_slas.sla_name} in ('Time to first response','Time to response - Ticket re-opened - SLA restarted'))
                then 'Inside SLA'
          --else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA"
  }

  dimension: sla_calculation {
    type: string
    label: "SLA Status"
    sql: case
          when  (${project_key} = 'CD' AND ${issue_category} = 'Mass Update' and ${days_time_since_created} > 4)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Urgent' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 4)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'High' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 12)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Medium' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 60)
                then 'Outside SLA'
          when  (${project_key} = 'CD' AND ${priority} = 'Low' AND ${issue_category} <> 'Mass Update' AND ${days_time_since_created} > 7)
                then 'Outside SLA'
          when  (${project_key} in ('OSHD', 'COHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to resolution','Time to Resolution - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          when  (${project_key} in ('OSHD', 'COHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to first response','Time to response - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA"
  }

  dimension: sla_calculation_temporary {
    type: string
    label: "SLA Status Time to Resolution (Questions & Issues/ Customer Requests)"
    sql: case
           when  (${project_key} in ('OSHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to Resolution SLA - For Questions & Issues'))
                then 'Outside SLA'
          when  (${project_key} in ('OSHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to Resolution SLA - For Customer Requests'))
                then 'Outside SLA'
          when  (${project_key} in ('OSHD') AND ${jira_slas.is_sla_breached} = 'No' AND ${jira_slas.sla_name} in ('Time to Resolution SLA - For Customer Requests'))
                then 'Inside SLA'
          --else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA for OSHD (Questions & Issues/ Customer Requests)"
  }

  dimension: sla_calculation_total_processing_time {
    type: string
    label: "SLA Status for 'Total Processing Time'"
    group_label: "Total Processing Time (TPT)"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Total Processing Time'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'Total Processing Time'"
  }

  dimension: is_sla_calculation_total_processing_time_less_24 {
    type: yesno
    label: "Is 'Total Processing Time'(TPT) solved within than 24hs?"
    group_label: "Total Processing Time (TPT)"
    sql:  ${jira_slas.sla_name} = 'Total Processing Time' and ${jira_slas.elapsed_time_business_hs_open} <= 24;;
    description: "Calculate if ticket TPT SLA elapsed time is less than 24hs"
  }

  dimension: sla_calculation_total_resolution_time {
    type: string
    label: "SLA Status for 'Total Resolution Time'"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Total Resolution Time'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'Total Resolution Time'"
  }

  dimension: sla_calculation_pending_requestor_sla {
    type: string
    label: "SLA Status for 'Pending Requestor SLA'"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Pending Requestor SLA'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'Pending Requestor SLA'"
  }

  dimension: sla_calculation_l3_processing_time {
    type: string
    label: "SLA Status for 'Escalation SLA'"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('L3 Processing Time'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'L3 Processing Time'"
  }

  dimension: created_month_half {
    type: string
    sql:  case
           when extract(day from ${created_at_raw}) between 1 and 15 then '1st half'
           else '2nd half' end  ;;
    description: "Specify if issue was created in 1st or 2nd half of the month."
  }


 dimension: is_resolved_before_due_date  {
    label: "Is Resolved Before Due Date?"
    group_label: "Due Date"
    type: yesno
    sql:  case
      when ${resolved_at_raw} < ${due_date_raw} then true end;;
    description: "True if resolution date is before due date"
  }

   dimension: is_resolved_after_due_date  {
    label: "Is Resolved After Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: ${resolved_at_date} > ${due_date_date};;
    description: "True if resolution date is after due date"
  }

   dimension: is_resolved_on_due_date  {
    label: "Is Resolved On Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: ${resolved_at_date} = ${due_date_date};;
    description: "True if resolution date is the same as the due date"
  }


  dimension: is_resolved_before_or_on_due_date  {
    label: "Is Resolved Before or On Due Date?"
    group_label: "Due Date"
    type: yesno
    sql:  case
            when ${created_at_date} = ${due_date_date} and ${resolved_at_date} = ${due_date_date}
              then true
            when ${resolved_at_date} < ${due_date_date}
              then true
          end;;
    description: "Custom definition for PSD. True if resolved before due date, or resolved on due date when created on due date"
  }

  dimension: is_resolved_before_original_due_date  {
    label: "Is Resolved Before Original Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: case
      when ${resolved_at_raw} < ${customfield_15120_original_due_date_raw} then true
    end ;;
    description: "True if resolution date is before the original due date"
  }

  dimension: is_resolved_before_or_on_original_due_date  {
    label: "Is Resolved Before or On Original Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: case
      when ${created_at_date} = ${customfield_15120_original_due_date_date} and ${resolved_at_date} = ${customfield_15120_original_due_date_date}
        then true
      when ${resolved_at_date} < ${customfield_15120_original_due_date_date}
        then true
    end ;;
    description: "True if resolved before the original due date, or resolved on original due date when created on original due date"
  }

  dimension: is_resolved_48h_before_due_date {
    label: "Is Resolved 48h Before Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: CASE
          WHEN ${resolved_at_raw} <= DATEADD(hour, -48, ${due_date_raw})
            THEN TRUE
        END ;;
    description: "True if resolution date is 48 hours or more before due date"
  }

  dimension: is_resolved_48h_before_original_due_date {
    label: "Is Resolved 48h Before Original Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: CASE
          WHEN ${resolved_at_raw} <= DATEADD(hour, -48, ${customfield_15120_original_due_date_raw})
            THEN TRUE
        END ;;
    description: "True if resolution date is 48 hours or more before original due date"
  }

  dimension: is_department_resolved_48h_before_due_date {
    label: "Department Resolved 48h Before Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: CASE
         WHEN ${department_resolution_time_stop_time} <= DATEADD(hour, -48, ${due_date_raw})
           THEN TRUE
       END ;;
    description: "True if department resolution time stop is 48 hours or more before due date"
  }

  dimension: is_department_resolved_48h_before_original_due_date {
    label: "Department Resolved 48h Before Original Due Date?"
    group_label: "Due Date"
    type: yesno
    sql: CASE
         WHEN ${department_resolution_time_stop_time} <= DATEADD(hour, -48, ${customfield_15120_original_due_date_raw})
           THEN TRUE
       END ;;
    description: "True if department resolution time stop is 48 hours or more before original due date"
  }

  dimension: hrx_daily_tasks_category {
    type: string
    description: "Custom Categorization for HRX daily tasks"
    group_label: "HRX dimensions"
    sql: case
          -- verif letter
            when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team' and ${has_linked_hoesd_issues} = 'No'
              then 'HRX - Verification Letter - Actionable'
            when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} = 'Pending Another Team' and ${has_linked_hoesd_issues} = 'No'
              then 'HRX - Verification Letter - Not Actionable'

      -- redlines
      when ${issue_type} = 'Subtask' and ${issue_summary} ilike '%HR to Execute%' and ${sop_team} = 'HR Experience' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team'
      then 'HRX - Redlines - Actionable'
      when ${redlining_type} in ('off_plaform', 'on_platform') and ${issue_description} not ilike '%admin.deel.training%' and ${issue_description} not ilike '%Deel QA%' and ${status_category} in ('In Progress', 'To Do')
      then 'HRX - Redlines - Not Actionable'

      -- terminations
      when ${issue_type} = 'Legal - Terminations' and ${status_name} in ('HRX Review', 'Client Approval', 'EOR Signing', 'Pending wet ink', 'Pending affiliate', 'Pending end date') and ${status_category} in ('In Progress', 'To Do')
      then 'HRX - Terminations - Actionable'
      when ${issue_type} = 'Legal - Terminations' and ${status_category} in ('In Progress', 'To Do')
      then 'HRX - Terminations - Not Actionable'

      -- resignations
      when ${issue_type} = 'HRX - Resignations' and ${status_name} in ('HRX Review', 'Client Approval', 'EOR Signing', 'Pending wet ink', 'Pending affiliate', 'Pending end date') and ${status_category} in ('In Progress', 'To Do')
      then 'HRX - Resignations - Actionable'
      when ${issue_type} = 'HRX - Resignations' and ${status_category} in ('In Progress', 'To Do')
      then 'HRX - Resignations - Not Actionable'

      -- GSC Requests
      when ${project_key} in ('HRX', 'COHD', 'OSHD') and ${issue_type} = 'QES Request' and ${status_category} in ('In Progress', 'To Do')
      then 'HRX - GSC Request - Actionable'
      when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team' and ${has_linked_hoesd_issues} = 'Yes'
      then 'HRX - GSC Request - Actionable'
      when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} = 'Pending Another Team' and ${has_linked_hoesd_issues} = 'Yes'
      then 'HRX - GSC Request - Not Actionable'

      -- other
      when ${ops_service_help_desk_subgroup} = 'Employee Experience Service Desk' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team'
      then 'HRX - Other - Actionable'
      when ${ops_service_help_desk_subgroup} = 'Employee Experience Service Desk' and ${status_category} in ('In Progress', 'To Do') and ${status_name} = 'Pending Another Team'
      then 'HRX - Other - Not Actionable'
      end
      ;;
  }

  dimension: is_created_over_14d_ago_aged_or_expired {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is aged or expired - created over 14d ago"
    sql: datediff('minute', ${created_at_time}, current_timestamp()) / 60 / 24 > 14 ;;
    description: "Custom field for HRX to flag if ticket is aged (created over 14 days ago)"
  }

  dimension: gtm_stakeholder_label {
    type: string
    label: "Stakeholder Label Array"
    group_label: "GTM"
    sql: CASE WHEN ${issue_type} = 'GTM Task' then ${label_tag} end;;
    description: "The tickets stakeholder category - only relates to GTM project."
  }

  dimension: was_nps_customer_contacted {
  label: "Was NPS Customer Contacted?"
  group_label: "OPS Feedback - NPS"
  type: yesno
  sql: iff( COALESCE(${opsf_nps_first_call_result}, ${opsf_nps_first_email_result}, ${opsf_nps_second_call_result}) IS NOT NULL, true, false);;
  description: "Flags if NPS survey responder was reached out by team"
  }

  dimension: days_open_or_resolved {
    type: number
    sql: coalesce(${days_open}, ${days_time_from_opened_to_resolved}) ;;
    description: "The number of days that the issue has been open (if not resolved) or the number of days until it was resolved. This can be used if you want to look at time taken to resolve a ticket and include tickets that are not yet resolved."
  }

  dimension: is_created {
    label: "Is Created"
    type: yesno
    sql: iff(${created_at_date} is not null, true, false) ;;
    hidden: yes
  }

  dimension: is_resolved {
    label: "Is Resolved"
    type: yesno
    sql: iff(${resolved_at_date} is not null, true, false) ;;
    hidden: yes
  }

#}

#######################
#      MEASURES       #
#######################

#{

#{

#######################
#  General Measures.  #
#######################

#{
  measure: count_incorrectly_requested {
    type: count_distinct
    sql: case when ${is_incorrectly_requested} = 'Yes' then ${issue_id} end ;;
    drill_fields: [issue_detail*]
    description: "Total Issues Incorretly Escalated"
  }

  measure: incorrectly_requested_percentage {
    type: number
    value_format: "0.0%"
    sql: ${count_incorrectly_requested}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [issue_detail*]
    description: "% Issues Incorretly Requested"
  }

 measure: bug_percentage {
   type: number
   value_format: "0.0%"
   sql: ${count_bugs}* 1.0 /NULLIF(${count},0) ;;
   drill_fields: [issue_detail*]
  description: "% issue type = 'bug' Over total"
 }


  measure: count_cs_dev_bug {
    type: count_distinct
    sql: case when ${is_cs_dev_bug} = 'Yes' then ${issue_id} end ;;
    description: "Total Issues for CS-DEV & issue type = 'bug'"
  }

measure: count_cs_dev_tickets {
  type: count_distinct
  sql: case
          when ${project_name} = 'CS-DEV' then ${issue_id}
          when ${ops_service_help_desk_subgroup} = 'TechOps - Product Bug Reporting & Technical Operations Request' then ${issue_id}
      end ;;
    drill_fields: [csdev_detail*]
  description: "Total CS-DEV Issues "
  }

   measure: cs_dev_tickets_rate {
     type: number
     value_format: "0.0%"
     sql: ${count_cs_dev_tickets}* 1.0 /NULLIF(${count},0) ;;
     drill_fields: [csdev_detail*]
    description: "% Issues for CS-DEV Over total"
   }

   measure: cs_dev_production_bug_rate {
     type: number
     value_format: "0.0%"
     sql: ${count_cs_dev_bug}* 1.0 /NULLIF(${count},0) ;;
     drill_fields: [csdev_detail*]
    description: "% Issues with a production bug Over total"
   }

   measure: count_bugs {
     type: count_distinct
     sql: case when ${issue_type_is_bug} = 'Yes' then ${issue_id} end ;;
     drill_fields: [issue_detail*]
    description: "Total Issues with issue type = 'bug'"
   }

    measure: reopen_rate {
      type: number
      value_format: "0.0%"
      sql: ${count_reopened}* 1.0 /NULLIF(${count},0) ;;
      description: "% Issues Reopened Over total"

    }

    measure: count_distinct_dates {
      label: "Count Distinct Dates Created"
      type: count_distinct
      sql: ${created_at_date} ;;
      drill_fields: [issue_detail* ]
      description: "Count Distinct Dates for the aggregated JIRA Issues"
    }

  measure: count_distinct_assignees {
    label: "Count Distinct Assignees"
    type: count_distinct
    sql: ${assignee_name} ;;
    drill_fields: [assignee_name, count ]
    description: "Count Distinct Assignees for the aggregated JIRA Issues"
  }

    measure: count {
      type: count
      drill_fields: [issue_detail*]
      link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
      link: {label: "EA Redlining - detailed list"  url: "{{ ea_redlining_drill_down._link }}&sorts=fact_jira_issues.created_at_time+asc"}
      link: {label: "GSC Tasks - detailed list"  url: "{{ gsc_transfer_tasks._link }}&sorts=fact_jira_issues.customfield_17710_requested_date_gsc_to_fill_in_date+asc"}
      description: "This measure provides a count of all records, allowing users to drill into detailed information about each issue. The provided links direct to detailed lists for HRX Daily Tasks and EA Redlining, sorted by relevant metrics."
    }

    measure: count_off_platform_redlining_level_1 {
      type: count
      drill_fields: [issue_detail*]
      filters: [off_platform_redlining_level: "Level 1 - Manual redline request, Level 2 - EA change required, Level 3 - Escalated to HRX"]
      link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
      description: "This measure provides a count of all off-platform redlining issues categorized as Level 1, which includes manual redline requests, and escalations up to Level 3. Users can drill into detailed information about each issue and view a sorted detailed list of HRX Daily Tasks."
    }

    measure: count_off_platform_redlining_level_2 {
      type: count
      drill_fields: [issue_detail*]
      filters: [off_platform_redlining_level: "Level 2 - EA change required, Level 3 - Escalated to HRX"]
      link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
      description: "This measure provides a count of all off-platform redlining issues categorized as Level 2, which includes EA change requests and escalations up to Level 3. Users can drill into detailed information about each issue and view a sorted detailed list of HRX Daily Tasks."
    }

    measure: count_off_platform_redlining_level_3 {
      type: count
      drill_fields: [issue_detail*]
      filters: [off_platform_redlining_level: "Level 3 - Escalated to HRX"]
      link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
      description: "This measure provides a count of all off-platform redlining issues categorized as Level 3, which includes issues escalated to HRX. Users can drill into detailed information about each issue and view a sorted detailed list of HRX Daily Tasks."
    }

    measure: total_story_points {
      type: sum
      sql: ${TABLE}.story_points ;;
      description: "Total Story Points assigned to the Issue"
    }

    measure: count_outside_sla {
      label: "Count Outside Time To Resolution SLA"
      type: count_distinct
      sql: case
          when ${sla_calculation_time_to_resolution} = 'Outside SLA' then ${issue_id}
    end;;
      filters: {
        field: sla_calculation_time_to_resolution
        value: "Outside SLA"
      }
      drill_fields: [issue_detail*]
      description: "Total issues with TTR(Time to Resolution) SLA Breached"
    }

    measure: count_outside_sla_frt {
      label: "Count Outside First Response SLA"
      type: count_distinct
      sql: case
          when ${sla_calculation_frt} = 'Outside SLA' then ${issue_id}
    end;;
      filters: {
        field: sla_calculation_frt
        value: "Outside SLA"
      }
      drill_fields: [issue_detail*]
      description: "Total issues with FRT(First Response Time) SLA Breached"
    }

    measure: count_outside_sla_frt_ttr {
      label: "Count Outside SLA"
      type: count_distinct
      sql: case
          when ${sla_calculation} = 'Outside SLA' then ${issue_id}
    end;;
      filters: {
        field: sla_calculation
        value: "Outside SLA"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with either FRT(First Response Time) & TTR(Time to Resolution) SLA Breached"

    }

   measure: count_outside_sla_temporary {
     type: count_distinct
     label: "Count Outside SLA OSHD (Questions & Issues/ Customer Requests) "
     sql: case
         when ${sla_calculation_temporary} = 'Outside SLA' then ${issue_id}
   end;;
     filters: {
       field: sla_calculation_temporary
       value: "Outside SLA"
     }
     drill_fields: [issue_detail*]
    description: "temporary calculation for OSHD Customer Requested until SLAs are productized"
   }

    measure: count_outside_sla_total_processing_time {
      type: count_distinct
      label: "Count Outside SLA 'Total Processing Time' "
      group_label: "Total Processing Time (TPT)"
      sql: case
          when ${sla_calculation_total_processing_time} = 'Outside SLA' then ${issue_id}
    end;;
      filters: {
        field: sla_calculation_total_processing_time
        value: "Outside SLA"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with TPT(Total Processing Time) SLA Breached"
    }

    measure: pct_outside_total_processing_time {
      label: "% Outside SLA 'Total Processing Time'"
      group_label: "Total Processing Time (TPT)"
      type: number
      value_format: "0.0%"
      sql: ${count_outside_sla_total_processing_time}* 1.0 /NULLIF(${count},0) ;;
      drill_fields: [issue_detail*]
      description: "% of Issues with TPT(Total Processing Time) SLA Breached"
    }

  measure: count_sla_total_processing_time_less_than_24_hours {
    type: count
    label: "Count TPT solved within 24 Hours"
    group_label: "Total Processing Time (TPT)"
    filters: [is_sla_calculation_total_processing_time_less_24: "Yes"]
    drill_fields: [issue_detail*]
    description: "Count tickets that took less than 24 hours to solve TPT SLA"
  }

  measure: pct_sla_total_processing_time_within_24hs {
    label: "% TPT solved within 24hs"
    group_label: "Total Processing Time (TPT)"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_sla_total_processing_time_less_than_24_hours}/nullif(${count},0) * 100 ;;
    drill_fields: [issue_detail*]
    description: "Percentage of tickets that took less than 24 hours to solve TPT SLA"
  }

    measure: count_outside_sla_total_resolution_time {
      type: count_distinct
      label: "Count Outside SLA 'Total Resolution Time' "
      sql: case
          when ${sla_calculation_total_resolution_time} = 'Outside SLA' then ${issue_id}
    end;;
      filters: {
        field: sla_calculation_total_resolution_time
        value: "Outside SLA"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with TRT(Total Resolution Time) SLA Breached"
    }

    measure: count_outside_sla_pending_requestor_sla {
      type: count_distinct
      label: "Count Outside SLA 'Pending Requestor SLA' "
      sql: case
          when ${sla_calculation_pending_requestor_sla} = 'Outside SLA' then ${issue_id}
    end;;
      filters: {
        field: sla_calculation_pending_requestor_sla
        value: "Outside SLA"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with Pending Requestor SLA Breached"
    }

    measure: count_outside_l3_processing_time {
      type: count_distinct
      label: "Count Outside SLA 'L3 Processing Time' "
      sql: case
          when ${sla_calculation_l3_processing_time} = 'Outside SLA' then ${issue_id}
    end;;
      filters: {
        field: sla_calculation_l3_processing_time
        value: "Outside SLA"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with  L3 Processing Time SLA Breached"
    }

    measure: count_is_any_coreops_sla_breached {
      label: "Count any CoreOps SLA breached"
      group_label: "SLAs - Core OPS"
      type: count_distinct
      sql: case
          when ${is_any_coreops_sla_breached} = 'Yes' then ${issue_id}
    end;;
      filters: {
        field: is_any_coreops_sla_breached
        value: "Yes"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with at least 1 CoreOps SLA Breached"
    }

    measure: count_is_coreops_sla_response_breached {
      label: "Count CoreOps response SLA breached"
      group_label: "SLAs - Core OPS"
      type: count_distinct
      sql: case
          when ${is_coreops_sla_response_breached} = 'Yes' then ${issue_id}
    end;;
      filters: {
        field: is_coreops_sla_response_breached
        value: "Yes"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with CoreOps SLA Response Breached"
    }

    measure: count_is_coreops_sla_resolution_breached {
      label: "Count CoreOps resolution SLA breached"
      group_label: "SLAs - Core OPS"
      type: count_distinct
      sql: case
          when ${is_coreops_sla_resolution_breached} = 'Yes' then ${issue_id}
    end;;
      filters: {
        field: is_coreops_sla_resolution_breached
        value: "Yes"
      }
      drill_fields: [issue_detail*]
      description: "Total Issues with CoreOps SLA Resolution Breached"
    }

    measure: count_and_percentage_hovering {
      type: count
      drill_fields: [issue_detail*]
      html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
      description: "DIsplays Total Issues & shows % over total when hovering"
    }

    measure: number_of_open_issues {
      type: count

      filters: {
        field: status_category
        value: "-Done"
      }
      description: "Total Issues that are not in closed category"
      drill_fields: [issue_detail*]
    }

    measure: number_of_closed_issues {
      type: count

      filters: {
        field: status_category
        value: "Done"
      }
      description: "Total Issues that are  in closed category"
      drill_fields: [issue_detail*]
    }

    measure: distinct_issues {
      type: count_distinct
      sql: ${issue_id} ;;
      description: "Counts distinct Issues"
      drill_fields: [issue_detail*]
    }

    measure: count_l3_escalated {
      type: count_distinct
      sql: case when ${is_l3_escalated} = 'Yes' then ${issue_id} end;;
      filters: {
        field: is_l3_escalated
        value: "yes"
      }
      description: "Counts Issues  with tag l3_escalated"
      drill_fields: [issue_detail*]
    }

    measure: l3_escalated_pct {
      label: "L3 Escalated %"
      group_label: "CX Custom Measures"
      type: number
      value_format: "0.0%"
      sql: ${count_l3_escalated}* 1.0 /NULLIF(${count},0) ;;
      drill_fields: [issue_detail*]
      description: "% of Issues with L3_escalated tag Over total"
    }

  measure: count_issues_created {
    label: "Count Issues Created"
    group_label: "General Measures"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${issue_id};;
    filters: [is_created: "yes"]
    description: "Count of issues created."
  }

  measure: count_issues_resolved {
    label: "Count Issues Resolved"
    group_label: "General Measures"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${issue_id};;
    filters: [is_resolved: "yes"]
    description: "Count of issues resolved (Resolved At is not null)."
  }

  measure: perc_issues_resolved {
    label: "% Issues Resolved"
    group_label: "General Measures"
    type: number
    value_format_name: percent_0
    sql: ${count_issues_resolved} / nullif(${count_issues_created}, 0);;
    description: "Percentage of issues resolved (Resolved At is not null)."
  }

  measure: count_declined {
    label: "Count Declined"
    type: count_distinct
    sql: case
          when ${was_declined} = true then ${issue_id}
    end;;
    description: "Counts when Issues are labeled as declined"
    filters: {
      field: was_declined
      value: "Yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_perc_declined {
    label: "% Declined"
    type: number
    value_format: "0.0%"
    description: "% of issues labeled as declined over total"
    sql: ${count_declined}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*]
  }



  measure: count_reopened {
    label: "Count Reopened"
    type: count_distinct
    sql: case
          when ${label_was_reopened} = true then ${issue_id}
    end;;
    filters: {
      field: label_was_reopened
      value: "Yes"
    }
    description: "Counts issues labeled as re-opened"
    drill_fields: [issue_detail*]
  }

  measure: count_perc_reopened {
    label: "% Reopened"
    type: number
    value_format: "0.0%"
    sql: ${count_reopened}* 1.0 /NULLIF(${count},0);;
    description: "% of issues labeled as re-opened Over total"
    drill_fields: [issue_detail*]
  }

  measure: handled_by_service_ops {
    type: sum
    sql: case
          when ${team_handling} = 'Service Ops' then 1
          else 0
        end;;
    drill_fields: [issue_detail*]
    description: "Total Issues where team_handling = 'Service OPS'"
  }

  measure: count_escalated {
    type: sum
    sql: case
          when ${was_escalated} = true then 1
          else 0
        end;;
    drill_fields: [issue_detail*]
    description: "Total Issues that where ever in escalated status"
  }

  measure: escalated_pct {
    label: "Escalated %"
    type: number
    value_format: "0.0%"
    sql: ${count_escalated}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [issue_detail*]
    description: "% Issues that were ever in Escalated Status"
  }

  measure: count_escalated_to_payments_team {
    type: sum
    sql: case
          when ${was_escalated} = true and ${team_handling} = 'Payments Team' then 1
          else 0
        end;;
    drill_fields: [issue_detail*]
    description: "Total Issues where team_handling = 'Payments team'"
  }

  measure: number_of_tasks {
    type: count_distinct
    sql:
      CASE WHEN ${issue_type} = 'Task'
      THEN ${issue_id}
      END ;;
    drill_fields: [issue_detail*]
    description: "Total Issues with issue_type = 'Task'"
  }

  measure: done_vs_total_issues {
    type: number
    value_format: "0.0%"
    sql:${number_of_closed_issues}/NULLIF(${distinct_issues},0);;
    drill_fields: [issue_detail*]
    description: "% Closed Over Total Issues"
  }

  measure: count_percent {
    type: percent_of_total
    sql: ${count} ;;
    drill_fields: [issue_detail*]
    description: "Displays % over Total Issues"
  }

  measure: avg_number_of_total_assignees {
  type: average
  precision: 2
  value_format: "0.0"
  sql: ${number_of_total_assignees} ;;
  description: "Average total number of assignments for the issue, counting all assignee changes (including repeated assignments to the same person)."
  link: {
    label: "View Assignee History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Assignee&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

measure: avg_number_of_total_escalated_to {
  label: "Avg Number of Total 'Escalated to'"
  type: average
  precision: 2
  value_format: "0.0"
  sql: ${number_of_total_escalated_to} ;;
  description: "Average total number of times the issue was escalated, counting all changes (including repeated escalations to the same team/person)."
  link: {
    label: "View Escalated To History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Escalate%20to&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

measure: avg_number_of_distinct_assignees {
  type: average
  precision: 2
  value_format: "0.0"
  sql: ${number_of_distinct_assignees} ;;
  description: "Average number of unique users that have been assigned to the issue."
  link: {
    label: "View Assignee History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Assignee&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

measure: avg_number_of_distinct_escalated_to {
  type: average
  precision: 2
  value_format: "0.0"
  sql: ${number_of_distinct_escalated_to} ;;
  description: "Average number of unique users or teams to which the issue has been escalated."
  link: {
    label: "View Escalated To History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Escalate%20to&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

  measure: avg_number_of_comments {
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${number_of_comments} ;;
    drill_fields: [issue_detail*]
    description: "Average Number of Comments for the aggregated JIRA Issues"
  }


  measure: avg_number_of_escalated_issues_oshd {
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${oshd_number_of_escalated_tickets} ;;
    drill_fields: [issue_detail*]
    description: "Average Number of OSHD Issues Escalated"
  }

  measure: count_resolved_before_target_end {
    label: "Count Resolved before Target End"
    type: count_distinct
    sql: case
          when ${is_resolved_before_target_end} = true then ${issue_id}
    end;;
    filters: {
      field: is_resolved_before_target_end
      value: "Yes"
    }
    drill_fields: [issue_detail*]
    description: "Total Issues resolved before target end date"
  }

  measure: count_perc_resolved_before_target_end {
    label: "% Resolved before Target End (Inside Custom SLA)"
    type: number
    value_format: "0.0%"
    sql: ${count_resolved_before_target_end}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*]
    description: "% of Issues resolved before target end date"
  }

  measure: total_goisd_pto_days_requested {
    group_label: "GOISD"
    label: "Total number of days requested"
    type: sum
    sql: ${goisd_pto_days_requested};;
    drill_fields: [issue_detail*]
    description: "GOISD Service Desk: Total number of days requested -
    label: GOISD - Total number of days requested -
    Source: JIRA  - customfield_14028 -
    Business Owner: marta.zyla@deel.com."
  }

  measure: total_deduction_claim_in_mins {
    group_label: "GOISD"
    label: "Total Deduction Claim (in mins)"
    type: sum
    sql: ${customfield_19978_deduction_claim_in_mins} ;;
    description: "GOISD Service Desk: Total deduction claim (sum) in minutes -
    Label: GOISD - Total Deduction Claim (in mins) -
    Source: JIRA - customfield_19978 -
    Business Owner: olga.pastuszak@deel.com."
  }

  measure: avg_deduction_claim_in_mins {
    group_label: "GOISD"
    label: "Average Deduction Claim (in mins)"
    type: average
    sql: ${customfield_19978_deduction_claim_in_mins} ;;
    description: "GOISD Service Desk: Average deduction claim (in mins) -
    Label: GOISD - Average Deduction Claim (in mins) -
    Source: JIRA - customfield_19978 -
    Business Owner: olga.pastuszak@deel.com."
  }

  measure: total_deduction_claim_in_hours {
    group_label: "GOISD"
    label: "Total Deduction Claim (in hs)"
    type: sum
    value_format: "0.00"
    sql: ${customfield_19978_deduction_claim_in_mins}/60 ;;
    description: "GOISD Service Desk: Total deduction claim (sum) in hs -
    Label: GOISD - Total Deduction Claim (in hs) -
    Source: JIRA - customfield_19978 -
    Business Owner: olga.pastuszak@deel.com."
  }

  measure: avg_deduction_claim_in_hours {
    group_label: "GOISD"
    label: "Average Deduction Claim (in hs)"
    type: average
    value_format: "0.00"
    sql: ${customfield_19978_deduction_claim_in_mins}/60 ;;
    description: "GOISD Service Desk: Average deduction claim (in hs) -
    Label: GOISD - Average Deduction Claim (in hs) -
    Source: JIRA - customfield_19978 -
    Business Owner: olga.pastuszak@deel.com."
  }


  measure: count_created_mtd {
    type: count_distinct
    label: "Count Created MTD"
    sql: CASE WHEN
              date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${created_at_raw})
              THEN ${issue_id} ELSE NULL END ;;
    drill_fields: [issue_detail*]
    description: "Counts the aggregated Jira Issues for the current month to date"
  }

  measure: sum_size_workload {
    type: sum
    label: "Sum Workload"
    group_label: "Automations Team"
    sql: ${cxaa_size_workload};;
    drill_fields: [issue_detail*, cxaa_size_workload]
    description: "Displays the Total Workload for the aggregated JIRA Issues"
  }

  measure: max_priority_order {
    type: string
    sql: min(${TABLE}.priority_order);;
    group_label: "Priority metrics"
    description: "Displays the Highest Priority Order for the aggregated JIRA Issues"
  }

  measure: avg_priority_order {
    type: average
    value_format: "0.0"
    sql: split_part(${TABLE}.priority_order, ')', 1)::number;;
    group_label: "Priority metrics"
    description: "Average Priority Order for the aggregated JIRA Issues"
  }

  measure: avg_opsxqa_severity_impact {
    type: average
    label: " Average Severity / Impact"
    group_label: "OPS Feedback - OpsX QA"
    value_format: "0.0"
    sql: ${opsxqa_severity_impact};;
    drill_fields: [issue_detail*, opsxqa_severity_impact]
    description: "Average Severity Impact Order for the aggregated JIRA Issues
       Business Owner: emohamed.hamdy@deel.com"
  }

  measure: avg_opsxqa_score {
    type: average
    label: "Average Score"
    group_label: "OPS Feedback - OpsX QA"
    value_format: "0.0%"
    sql: ${opsxqa_score};;
    drill_fields: [issue_detail*, opsxqa_score]
    description: "Average Score for the aggregated JIRA Issues
    Business Owner: emohamed.hamdy@deel.com"
  }

  measure: count_opsxqa_clear_explanation_yes {
    label: "Count Clear Explanation"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_clear_explanation
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_clear_explanation]
    description: "Total Issues with Clear Explanation"
  }

  measure: perc_opsxqa_clear_explanation_yes {
    label: "% Clear Explanation"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_clear_explanation_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_clear_explanation]
    description: "% of Issues with Clear Explanation"
  }

  measure: count_opsxqa_expectations_yes {
    label: "Count Clear Expectations"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_expectations
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_expectations]
    description: "Total Issues with Clear Expectations"
  }

  measure: perc_opsxqa_expectations_yes {
    label: "% Clear Expectations"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_expectations_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_expectations]
    description: "% of Issues with Clear Expectations"
  }

  measure: count_opsxqa_empathy_yes {
    label: "Count Positive Empathy"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_empathy
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_empathy]
    description: "Total Issues with Empathy"
  }

  measure: perc_opsxqa_empathy_yes {
    label: "% Positive Empathy"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_empathy_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_empathy]
    description: "% of Issues with positive Empathy"
  }

  measure: count_opsxqa_tone_of_voice_yes {
    label: "Count Correct Tone of Voice"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_tone_of_voice
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_tone_of_voice]
    description: "Total Issues with Correct Tone of Voice"
  }

  measure: perc_opsxqa_tone_of_voice_yes {
    label: "% Correct Tone of Voice"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_tone_of_voice_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_tone_of_voice]
    description: "% of Issues with Correct Tone of Voice"
  }

  measure: count_opsxqa_record_keeping_yes {
    label: "Count Correct Record Keeping/Documentation"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_record_keeping
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_record_keeping]
    description: "Total Issues with Correct Documentation"
  }

  measure: perc_opsxqa_record_keeping_yes {
    label: "% Correct Record Keeping/Documentation"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_record_keeping_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_record_keeping]
    description: "% of Issues with Correct Documentation"
  }

  measure: count_opsxqa_broken_process_no {
    label: "Count No Broken Processes"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_broken_process
      value: "No"
    }
    drill_fields: [issue_detail*, opsxqa_broken_process]
    description: "Total Issues with no Broken Processes"
  }

  measure: perc_opsxqa_broken_process_no {
    label: "% Broken Processes"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_broken_process_no}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_broken_process]
    description: "% of Issues with no Broken Processes"
  }

  measure: count_opsxqa_completed_on_time_yes {
    label: "Count Completed on Time"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_completed_on_time
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_completed_on_time]
    description: "Total Issues Completed on Time"
  }

  measure: perc_opsxqa_completed_on_time_yes {
    label: "% Completed on Time"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_completed_on_time_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_completed_on_time]
    description: "% of Issues Completed on Time"
  }

  measure: count_opsxqa_activity_link_yes {
    label: "Count Correct Activity Link"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_activity_link
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_activity_link]
    description: "Total Issues with Correct Activity Link"
  }

  measure: perc_opsxqa_activity_link_yes {
    label: "% Correct Activity Link"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_activity_link_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_activity_link]
    description: "% of Issues with Correct Activity Link"
  }

  measure: count_opsxqa_activity_on_time_yes {
    label: "Count Correct Activity on Time"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_activity_on_time
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_activity_on_time]
    description: "Total Issues with Activity on Time"
  }

  measure: perc_opsxqa_activity_on_time_yes {
    label: "% Activity on Time"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_activity_on_time_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_activity_on_time]
    description: "% of Issues with  Activity on Time"
  }

  measure: count_opsxqa_activity_logged_yes {
    label: "Count Correct Activity Logged"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_activity_logged
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_activity_logged]
    description: "Total Issues with Activity Logged"
  }

  measure: perc_opsxqa_activity_logged_yes {
    label: "% Activity Looged"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_activity_logged_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_activity_logged]
    description: "% of Issues with  Activity Logged"
  }

  measure: count_opsxqa_obm_deck_filled_yes {
    label: "Count OBM Deck Filled"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_obm_deck_filled
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_obm_deck_filled]
    description: "Total Issues with OBM deck filled"
  }

  measure: perc_opsxqa_obm_deck_filled_yes {
    label: "% OBM Deck Filled"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_obm_deck_filled_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_obm_deck_filled]
    description: "% of Issues with  OBM deck filled"
  }

  measure: count_opsxqa_gp_pitched_yes {
    label: "Count GP Pitched"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_gp_pitched
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_gp_pitched]
    description: "Total Issues with GP Pitched"
  }

  measure: perc_opsxqa_gp_pitched_yes {
    label: "% GP Pitched"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_gp_pitched_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_gp_pitched]
    description: "% of Issues with  GP Pitched"
  }

  measure: count_opsxqa_go_live_date_admin_date_yes {
    label: "Count Correct Go Live date + Admin date"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_go_live_date_admin_date
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_go_live_date_admin_date]
    description: "Total Issues with Correct Go Live date + Admin date"
  }

  measure: perc_opsxqa_go_live_date_admin_date_yes {
    label: "% Correct Go Live date + Admin date"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_go_live_date_admin_date_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_go_live_date_admin_date]
    description: "% of Issues with  Correct Go Live date + Admin date"
  }

  measure: count_opsxqa_date_pushed_activity_logged_yes {
    label: "Count Correct Activity Logged if Date pushed"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: {
      field: opsxqa_date_pushed_activity_logged
      value: "Yes"
    }
    drill_fields: [issue_detail*, opsxqa_date_pushed_activity_logged]
    description: "Total Issues with Correct Activity Logged if Date pushed"
  }

  measure: perc_opsxqa_date_pushed_activity_logged_yes {
    label: "% Correct Activity Logged if Date pushed"
    group_label: "OPS Feedback - OpsX QA"
    type: number
    value_format: "0.0%"
    sql: ${count_opsxqa_date_pushed_activity_logged_yes}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*, opsxqa_date_pushed_activity_logged]
    description: "% of Issues with  Correct Activity Logged if Date pushed"
  }

  measure: count_opsxqa_enablement_feedback_submitted {
    label: "Count CXEN Feedback Submitted"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [project_key: "CXEN"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Enablement CXEN feedback submitted"
  }

  measure: count_opsxqa_cxaa_feedback_submitted {
    label: "Count CXAA Feedback Submitted"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [project_key: "CXAA"]
    drill_fields: [issue_detail*]
    description: "Total Issues with CXAA feedback submitted"
  }

  measure: count_opsxqa_product_feedback_submitted {
    label: "Count Product Feedback Submitted"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [project_key: "PF"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Product PF feedback submitted"
  }

  dimension: is_risk_feedback_submitted{
    label: "Is Risk Feedback Submitted?"
    group_label: "OPS Feedback - OpsX QA"
    hidden: yes
    type: yesno
    sql:  ${project_key} = 'POST' AND ${issue_type} != 'OpsX - QA' AND ${status_name} NOT IN ('Feedback Provided', 'Pending Feedback');;
    description: "True if the Onboarding Escalation got delayed. On Boarding Escalation Link is not null"
  }

  measure: count_opsxqa_risk_feedback_submitted {
    label: "Count Risk Feedback Submitted"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [is_risk_feedback_submitted: "Yes"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Risk POST feedback submitted"
  }

  measure: count_opsxqa_open_deel_feedback_submitted {
    label: "Count Open Deel Feedback Submitted"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [project_key: "ODF", project_key: "KSD"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Open Deel Feedback (ODF) & Knowledge Team Service Desk (KSD)feedback submitted"
  }

  measure: count_opsxqa_enablement_feedback_implemented {
    label: "Count CXEN Feedback Implemented"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [project_key: "CXEN", status_category: "Done"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Enablement CXEN feedback implemented"
  }

  measure: count_opsxqa_cxaa_feedback_implemented {
    label: "Count CXAA Feedback Implemented"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [project_key: "CXAA", status_category: "Done"]
    drill_fields: [issue_detail*]
    description: "Total Issues with CXAA feedback implemented"
  }

  dimension: is_product_feedback_implemented{
    label: "Is Product Feedback Implemented?"
    group_label: "OPS Feedback - OpsX QA"
    hidden: yes
    type: yesno
    sql:  ${project_key} = 'PF' AND (
                    ${status_name} LIKE '%On the roadmap%'
                    OR ${status_name} LIKE '%Complete - customer informed%'
                    OR ${status_name} LIKE '%Complete - Item delivered%'
                );;
    description: "True if the Onboarding Escalation got delayed. On Boarding Escalation Link is not null"
  }

  measure: count_opsxqa_product_feedback_implemented {
    label: "Count Product Feedback Implemented"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [is_product_feedback_implemented: "Yes"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Product PF feedback implemented"
  }

  dimension: is_risk_feedback_implemented{
    label: "Is Risk Feedback Implemented?"
    group_label: "OPS Feedback - OpsX QA"
    hidden: yes
    type: yesno
    sql:  ${project_key} = 'POST' AND ${issue_type} != 'OpsX - QA' AND (
                    ${status_name} LIKE '%Resolved%'
                    OR ${status_name} LIKE '%Risk Mitigated%'
                );;
    description: "True if the Onboarding Escalation got delayed. On Boarding Escalation Link is not null"
  }

  measure: count_opsxqa_risk_feedback_implemented {
    label: "Count Risk Feedback Implemented"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [is_risk_feedback_implemented: "Yes"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Risk POST feedback implemented"
  }

  measure: count_opsxqa_open_deel_feedback_implemented {
    label: "Count Open Deel Feedback Implemented"
    group_label: "OPS Feedback - OpsX QA"
    type: count
    filters: [project_key: "ODF", project_key: "KSD", status_category: "Done"]
    drill_fields: [issue_detail*]
    description: "Total Issues with Open Deel Feedback (ODF) & Knowledge Team Service Desk (KSD) feedback implemented"
  }

  measure: sum_number_of_questions_in_questionnaire {
    type: sum
    label: "Sum Number of Questions in Questionnaire"
    sql: ${number_of_questions_in_questionnaire};;
    drill_fields: [issue_detail*, number_of_questions_in_questionnaire]
    description: "Displays the Total Sum of questions in questionnaire for the aggregated JIRA Issues"
  }

  measure: sum_number_of_questions_escalated {
    type: sum
    label: "Sum Number of Questions Escalated"
    sql: ${customfield_15142_number_of_questions_escalated};;
    drill_fields: [issue_detail*, customfield_15142_number_of_questions_escalated]
    description: "Displays the Total Sum of questions Escalated for the aggregated JIRA Issues"
  }

  measure: sum_of_monthly_automation_hours {
    label: "Monthly Automation Hours Total"
    group_label: "PSP"
    type: sum
    sql: ${customfield_19518_monthly_automation_hours};;
    drill_fields: [issue_detail*, customfield_19518_monthly_automation_hours]
    description: "Sum of customfield_19518_monthly_automation_hours"
  }

  measure: avg_of_monthly_automation_hours {
    label: "Monthly Automation Hours Avg"
    group_label: "PSP"
    type: average
    value_format: "0.00"
    sql: ${customfield_19518_monthly_automation_hours};;
    drill_fields: [issue_detail*, customfield_19518_monthly_automation_hours]
    description: "Average of customfield_19518_monthly_automation_hours"
  }

  measure: count_onboarding_escalations {
    group_label: "CS Onboarding"
    label: "Count Onboarding Escalations"
    description: "Count of issues with Project Key = 'POST' and Issue Type = 'Onboarding Escalations' | Owned by Gonçalo Rebelo"
    sql: ${issue_id};;
    type: count_distinct
    filters: [project_key: "POST", issue_type: "Onboarding Escalations"]
  }


#}

#######################
#  TIME to X Measures #
#######################

#{

  measure: avg_minutes_from_created_to_escalated {
    type: average
    label: "Avg minutes from created to escalated"
    group_label: "Time since created"
    value_format: "0.0"
    sql: datediff('minute', ${sla_starting_timer_raw}, ${was_escalated_at_raw}) ;;
    description: "Average Minutes from issue was created to escalated"
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_from_created_to_escalated {
    type: number
    label: "Median minutes from created to escalated"
    group_label: "Time since created"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_starting_timer_raw}, ${was_escalated_at_raw})) ;;
    description: "Median Minutes from issue was created to escalated"
    drill_fields: [issue_detail*]
  }

  measure: avg_minutes_from_escalated_to_resolved {
    type: average
    label: "Avg minutes from escalated to resolved"
    group_label: "Time since created"
    value_format: "0.0"
    sql: datediff('minute', ${was_escalated_at_raw}, ${resolved_at_raw}) ;;
    description: "Average Minutes from issue was escalated to resolved"
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_from_escalated_to_resolved {
    type: number
    label: "Median minutes from escalated to resolved"
    group_label: "Time since created"
    value_format: "0.0"
    sql: median(datediff('minute', ${was_escalated_at_raw}, ${resolved_at_raw})) ;;
    description: "Median Minutes from issue was escalated to resolved"
    drill_fields: [issue_detail*]
  }

  measure: avg_hs_to_resolution {
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${hours_to_resolution} ;;
    drill_fields: [issue_detail*]
    description: "Average Hours spent until the Issue was resolved"
  }

  measure: median_hs_to_resolution {
    type: number
    value_format: "0.00"
    sql: median(${hours_to_resolution}) ;;
    drill_fields: [issue_detail*]
    description: "Median Hours spent until the Issue was resolved"
  }

  measure: hours_to_resolution_p90 {
    type: percentile
    percentile: 90
    label: "Hours to Solve p90"
    group_label: "Time to Solve"
    value_format: "[hh]:mm:ss"
    sql: ${hours_to_resolution}/24;;
    filters: [status_category: "Done"]
    drill_fields: [issue_detail*]
    description: "90 percentile hours from created to solved for the aggregated Issues"
  }

  measure: days_to_resolution_p90 {
    type: percentile
    percentile: 90
    label: "Time to Solve p90"
    group_label: "Time to Solve"
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    sql: ${hours_to_resolution}/24;;
    filters: [status_category: "Done"]
    drill_fields: [issue_detail*]
    description: "90 percentile time from created to solved for the aggregated Issues"
  }

  measure: hours_to_resolution_p95 {
    type: percentile
    percentile: 95
    label: "Hours to Solve p95"
    group_label: "Time to Solve"
    value_format: "[hh]:mm:ss"
    sql: ${hours_to_resolution}/24;;
    filters: [status_category: "Done"]
    drill_fields: [issue_detail*]
    description: "95 percentile time from created to solved for the aggregated Issues"
  }

  measure: days_to_resolution_p95 {
    type: percentile
    percentile: 95
    label: "Time to Solve p95"
    group_label: "Time to Solve"
    value_format: "[>=1]d\"days\" h\"h\" m\"m\" s\"s\";h\"h\" m\"m\" s\"s\"; 0s"
    sql: ${hours_to_resolution}/24;;
    filters: [status_category: "Done"]
    drill_fields: [issue_detail*]
    description: "95 percentile time from created to solved for the aggregated Issues"
  }

  measure: avg_hs_to_epic_completion {
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${epic_completion_time} ;;
    drill_fields: [issue_detail*]
    description: "Average Hours spent until the epic was completed"
  }

  measure: median_hs_to_epic_completion {
    type: number
    value_format: "0.00"
    sql: median(${epic_completion_time}) ;;
    drill_fields: [issue_detail*]
    description: "Median Hours spent until the epic was completed"
  }

  measure: total_hs_to_epic_completion {
    type: number
    value_format: "0.00"
    sql: sum(${epic_completion_time}) ;;
    drill_fields: [issue_detail*]
    description: "Total Hours spent until the epic was completed"
  }

### TIME FROM NEW TO RESOLUTION (excluding escalated tickets) - TEAM PERFORMANCE MEASURE ###

#{
    measure: avg_minutes_to_resolve_from_new_excl_escalations {
      type: average
      label: "Avg minutes to resolve (escalations excluded)"
      group_label: "Time from new to resolved (escalations excluded)"
      value_format: "0.0"
      sql: ${minutes_time_from_opened_to_resolved} - coalesce(${oshd_duration_min_of_escalated_tickets},0) ;;
      drill_fields: [issue_detail*]
      description: "Average Minutes elapsed from the Issue SLA started until it was resolved excluding escalation time"
    }

    measure: median_minutes_to_resolve_from_new_excl_escalations {
      type: number
      label: "Median minutes to resolve (escalations excluded)"
      group_label: "Time from new to resolved (escalations excluded)"
      value_format: "0.0"
      sql: median(${minutes_time_from_opened_to_resolved} - coalesce(${oshd_duration_min_of_escalated_tickets},0)) ;;
      drill_fields: [issue_detail*]
      description: "Median minutes elapsed from the Issue SLA started until it was resolved excluding escalation time"
    }

    measure: avg_hours_to_resolve_from_new_excl_escalations {
      type: average
      label: "Avg hours to resolve"
      group_label: "Time from new to resolved (escalations excluded)"
      value_format: "0.0"
      sql: ${minutes_time_from_opened_to_resolved}/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60 ;;
      drill_fields: [issue_detail*]
      description: "Average Hours elapsed from the Issue SLA started until it was resolved excluding escalation time"
    }

    measure: median_hours_to_resolve_from_new_excl_escalations {
      type: number
      label: "Median hours to resolve"
      group_label: "Time from new to resolved (escalations excluded)"
      value_format: "0.0"
      sql: median(${minutes_time_from_opened_to_resolved}/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60) ;;
      drill_fields: [issue_detail*]
      description: "Median Hours elapsed from the Issue SLA started until it was resolved excluding escalation time"
    }

    measure: count_fincrime_accounts {
      type: sum
      sql: ${fincrime_accounts_count} ;;
      description: "Fincrime Numerical field which indicates the number of accounts being reviewed in the ticket"
    }

  measure: count_fincrime_accounts {
    label: "FinCrime Accounts #"
    group_label: "FinCrime"
    type: sum
    sql: ${fincrime_accounts_count} ;;
    description: "Fincrime Numerical field which indicates the number of accounts being reviewed in the ticket"
  }

  measure: count_fincrime_escalated_to_aml {
    label: "FinCrime Escalated to AML #"
    group_label: "FinCrime"
    type: count_distinct
    sql: CASE WHEN ${status_name} ILIKE '%BSA/AML%' THEN ${issue_id} END ;;
    drill_fields: [issue_detail*]
    description: "Count of issues escalated to BSA/AML based on status_name: status has BSA/AML in it"
  }

  measure: count_fincrime_not_escalated_to_aml {
    label: "FinCrime Not Escalated to AML #"
    group_label: "FinCrime"
    type: count_distinct
    sql: CASE WHEN ${status_name} NOT ILIKE '%BSA/AML%' THEN ${issue_id} END ;;
    description: "Count of FinCrime issues not escalated to BSA/AML based on status_name: status doesnt have BSA/AML in it"
  }

  measure: count_fincrime_passed {
    label: "FinCrime Passed #"
    group_label: "FinCrime"
    type: count_distinct
    sql: CASE WHEN ${status_name} not in ('Failed', 'Declined', 'BSA/AML - Unsafe') THEN ${issue_id} END ;;
    drill_fields: [issue_detail*]
    description: "Count of issues that dont have any of these statuses: ('Failed', 'Declined', 'BSA/AML - Unsafe')"
  }

  measure: pct_fincrime_passed {
    label: "FinCrime Passed %"
    group_label: "FinCrime"
    value_format: "0.00%"
    type: number
    sql: 1.00 * ${count_fincrime_passed} / nullif(${count}, 0) ;;
    drill_fields: [issue_detail*]
    description: "Percentage of issues that dont have any of these statuses: ('Failed', 'Declined', 'BSA/AML - Unsafe')"
  }

  measure: pct_fincrime_escalated_to_aml {
    label: "FinCrime Escalated to AML %"
    group_label: "FinCrime"
    value_format: "0.00%"
    type: number
    sql: 1.00 * ${count_fincrime_escalated_to_aml} / nullif(${count}, 0) ;;
    drill_fields: [issue_detail*]
    description: "Percentage of issues escalated to AML from FinCrime based on status_name: status has BSA/AML in it"
  }

  measure: pct_fincrime_not_escalated_to_aml {
    label: "FinCrime Not Escalated to AML %"
    group_label: "FinCrime"
    value_format: "0.00%"
    type: number
    sql: 1.00 * ${count_fincrime_not_escalated_to_aml} / nullif(${count}, 0) ;;
    drill_fields: [issue_detail*]
    description: "Percentage of issues not escalated to AML from FinCrime based on status_name: status has BSA/AML in it"
  }



  #}

### TIME FROM NEW TO RESOLUTION (including escalated tickets) - GENERAL MEASURE ###

#{
    measure: avg_minutes_to_resolve_from_new_incl_escalations {
      type: average
      label: "Avg minutes to resolve"
      group_label: "Time from new to resolved (escalations included)"
      value_format: "0.0"
      sql: ${minutes_time_from_opened_to_resolved};;
      drill_fields: [issue_detail*]
      description: "Average Minutes elapsed from the Issue SLA started until it was resolved including escalation time"
    }

    measure: median_minutes_to_resolve_from_new_incl_escalations {
      type: number
      label: "Median minutes to resolve"
      group_label: "Time from new to resolved (escalations included)"
      value_format: "0.0"
      sql: median(${minutes_time_from_opened_to_resolved}) ;;
      drill_fields: [issue_detail*]
      description: "Median minutes elapsed from the Issue SLA started until it was resolved including escalation time"
    }

    measure: avg_hours_to_resolve_from_new_incl_escalations {
      type: average
      label: "Avg hours to resolve"
      group_label: "Time from new to resolved (escalations included)"
      value_format: "0.0"
      sql: ${minutes_time_from_opened_to_resolved}/60 ;;
      drill_fields: [issue_detail*]
      description: "Average Hours elapsed from the Issue SLA started until it was resolved including escalation time"
    }

    measure: avg_days_to_resolve_from_new_incl_escalations {
      type: average
      label: "Avg days to resolve"
      group_label: "Time from new to resolved (escalations included)"
      value_format: "0.0"
      sql: datediff('day', ${sla_starting_timer_raw}, ${resolved_at_raw}) ;;
      drill_fields: [issue_detail*]
      description: "Average days elapsed from the Issue SLA started until it was resolved including escalation time"
    }

    measure: median_hours_to_resolve_from_new_incl_escalations {
      type: number
      label: "Median hours to resolve"
      group_label: "Time from new to resolved (escalations included)"
      value_format: "0.0"
      sql: median(${minutes_time_from_opened_to_resolved}/60) ;;
      drill_fields: [issue_detail*]
      description: "Median Hours elapsed from the Issue SLA started until it was resolved including escalation time"
    }

    measure: p95_hours_to_resolve_from_new_incl_escalations {
      type: percentile
      percentile: 95
      label: "P95 hours to resolve"
      group_label: "Time from new to resolved (escalations included)"
      value_format: "0.0"
      sql: ${minutes_time_from_opened_to_resolved}/60 ;;
      drill_fields: [issue_detail*]
      description: "P95 Hours elapsed from the Issue SLA started until it was resolved including escalation time"
    }

#}

### TIME FROM NEW TO FIRST RESPONSE ###

#{
    measure: avg_minutes_to_response_from_new {
      type: average
      label: "Avg minutes to first response"
      group_label: "Time to first response"
      value_format: "0.0"
      sql: ${minutes_time_to_first_response} ;;
      drill_fields: [issue_detail*]
      description: "Average minutes elapsed from the Issue SLA started until the 1st response time"
    }

    measure: median_minutes_to_response_from_new {
      type: number
      label: "Median minutes to first response"
      group_label: "Time to first response"
      value_format: "0.0"
      sql: median(${minutes_time_to_first_response}) ;;
      drill_fields: [issue_detail*]
      description: "Median minutes elapsed from the Issue SLA started until the 1st response time"
    }

    measure: avg_hours_to_response_from_new {
      type: average
      label: "Avg hours to first response"
      group_label: "Time to first response"
      value_format: "0.0"
      sql: ${minutes_time_to_first_response}/60 ;;
      drill_fields: [issue_detail*]
      description: "Average hours elapsed from the Issue SLA started until the 1st response time"
    }

    measure: median_hours_to_response_from_new {
      type: number
      label: "Median hours to first response"
      group_label: "Time to first response"
      value_format: "0.0"
      sql: median(${minutes_time_to_first_response}/60) ;;
      drill_fields: [issue_detail*]
      description: "Median hours elapsed from the Issue SLA started until the 1st response time"
    }

    measure: p95_hours_to_response_from_new {
      type: percentile
      label: "P95 hours to first response"
      group_label: "Time to first response"
      value_format: "0.0"
      percentile: 95
      sql: ${minutes_time_to_first_response}/60 ;;
      drill_fields: [issue_detail*]
      description: "P95 hours elapsed from the Issue SLA started until the 1st response time"
    }

#}

### TIME FROM FIRST RESPONSE TO RESOLUTION (excluding escalated tickets) - TEAM PERFORMANCE MEASURE ###

#{

    measure: avg_minutes_to_resolve_from_first_response_excl_escalations {
      type: average
      label: "Avg minutes to resolve"
      group_label: "Time from first response to resolved (escalations excluded)"
      value_format: "0.0"
      sql: ${minutes_time_from_first_response_to_resolved} - coalesce(${oshd_duration_min_of_escalated_tickets},0) ;;
      drill_fields: [issue_detail*]
      description: "Average minutes elapsed from the Issue had it first response until it was resolved excluding escalation time"
    }

    measure: median_minutes_to_resolve_from_first_response_excl_escalations {
      type: number
      label: "Median minutes to resolve"
      group_label: "Time from first response to resolved (escalations excluded)"
      value_format: "0.0"
      sql: median(${minutes_time_from_first_response_to_resolved} - coalesce(${oshd_duration_min_of_escalated_tickets},0)) ;;
      drill_fields: [issue_detail*]
      description: "Median minutes elapsed from the Issue had it first response until it was resolved excluding escalation time"
    }

    measure: avg_hours_to_resolve_from_first_response_excl_escalations {
      type: average
      label: "Avg hours to resolve"
      group_label: "Time from first response to resolved (escalations excluded)"
      value_format: "0.0"
      sql: ${minutes_time_from_first_response_to_resolved}/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60 ;;
      drill_fields: [issue_detail*]
      description: "Average hours elapsed from the Issue had it first response until it was resolved excluding escalation time"
    }

    measure: median_hours_to_resolve_from_first_response_excl_escalations {
      type: number
      label: "Median hours to resolve"
      group_label: "Time from first response to resolved (escalations excluded)"
      value_format: "0.0"
      sql: median(${minutes_time_from_first_response_to_resolved}/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60) ;;
      drill_fields: [issue_detail*]
      description: "Median hours elapsed from the Issue had it first response until it was resolved excluding escalation time"
    }

#}

### TIME FROM FIRST RESPONSE TO RESOLUTION (including escalated tickets) - GENERAL MEASURE ###

#{

    measure: avg_minutes_to_resolve_from_first_response_incl_escalations {
      type: average
      label: "Avg minutes to resolve"
      group_label: "Time from first response to resolved (escalations included)"
      value_format: "0.0"
      sql: ${minutes_time_from_first_response_to_resolved} ;;
      drill_fields: [issue_detail*]
      description: "Average minutes elapsed from the Issue had it first response until it was resolved"
    }

    measure: median_minutes_to_resolve_from_first_response_incl_escalations {
      type: number
      label: "Median minutes to resolve"
      group_label: "Time from first response to resolved (escalations included)"
      value_format: "0.0"
      sql: median(${minutes_time_from_first_response_to_resolved}) ;;
      drill_fields: [issue_detail*]
      description: "Median minutes elapsed from the Issue had it first response until it was resolved"
    }

    measure: avg_hours_to_resolve_from_first_response_incl_escalations {
      type: average
      label: "Avg hours to resolve"
      group_label: "Time from first response to resolved (escalations included)"
      value_format: "0.0"
      sql: ${minutes_time_from_first_response_to_resolved}/60 ;;
      drill_fields: [issue_detail*]
      description: "Average hours elapsed from the Issue had it first response until it was resolved"
    }

    measure: median_hours_to_resolve_from_first_response_incl_escalations {
      type: number
      label: "Median hours to resolve"
      group_label: "Time from first response to resolved (escalations included)"
      value_format: "0.0"
      sql: median(${minutes_time_from_first_response_to_resolved}/60)  ;;
      drill_fields: [issue_detail*]
      description: "Median hours elapsed from the Issue had it first response until it was resolved"
    }

#}

### TIME FROM NEW TO FIRST ASSIGNED ###

#{

    measure: avg_minutes_to_assign {
      type: average
      label: "Avg minutes to assign"
      group_label: "Time from new to first assigned"
      value_format: "0.0"
      sql: datediff('minute', ${created_at_raw}, ${first_assigned_at_time}) ;;
      drill_fields: [issue_detail*]
      description: "Average mintues elapsed from the Issue was created until it was first assigned"
    }

    measure: median_minutes_to_assign {
      type: number
      label: "Median minutes to assign"
      group_label: "Time from new to first assigned"
      value_format: "0.0"
      sql: median(datediff('minute', ${created_at_raw}, ${first_assigned_at_time})) ;;
      drill_fields: [issue_detail*]
      description: "Median minutes elapsed from the Issue was created until it was first assigned"
    }

    measure: avg_hours_to_assign {
      type: average
      label: "Avg hours to assign"
      group_label: "Time from new to first assigned"
      value_format: "0.0"
      sql: datediff('minute', ${created_at_raw}, ${first_assigned_at_time})/60 ;;
      drill_fields: [issue_detail*]
      description: "Average hours elapsed from the Issue was created until it was first assigned"
    }

    measure: median_hours_to_assign {
      type: number
      label: "Median hours to assign"
      group_label: "Time from new to first assigned"
      value_format: "0.0"
      sql: median(datediff('minute', ${created_at_raw}, ${first_assigned_at_time})/60) ;;
      drill_fields: [issue_detail*]
      description: "Median hours elapsed from the Issue was created until it was first assigned"
    }

#}

### TIME FROM NEW TO NOW (FOR UNRESOLVED TICKETS) ###

#{

    measure: avg_minutes_from_created_to_now {
      type: average
      label: "Avg minutes since created"
      group_label: "Time since created"
      value_format: "0.0"
      sql: case when ${resolved_at_raw} is null then datediff('minute', ${sla_starting_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end ;;
      drill_fields: [issue_detail*]
      description: "Average minutes elapsed since the Jira Issues was created until now"
    }

    measure: median_minutes_from_created_to_now {
      type: number
      label: "Median minutes since created"
      group_label: "Time since created"
      value_format: "0.0"
      sql: median(case when ${resolved_at_raw} is null then datediff('minute', ${sla_starting_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end) ;;
      drill_fields: [issue_detail*]
      description: "Median minutes elapsed since the Jira Issues was created until now"
    }

    measure: avg_hours_from_created_to_now {
      type: average
      label: "Avg hours since created"
      group_label: "Time since created"
      value_format: "0.0"
      sql: (case when ${resolved_at_raw} is null then datediff('minute', ${sla_starting_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end)/60 ;;
      drill_fields: [issue_detail*]
      description: "Average hours elapsed since the Jira Issues was created until now"
    }

    measure: median_hours_from_created_to_now {
      type: number
      label: "Median hours since created"
      group_label: "Time since created"
      value_format: "0.0"
      sql: median((case when ${resolved_at_raw} is null then datediff('minute', ${sla_starting_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end)/60)  ;;
      drill_fields: [issue_detail*]
      description: "Median hours elapsed since the Jira Issues was created until now"
    }

#}

    ### TIME FROM LAST UPDATE TO NOW OR RESOLVED ###

    dimension: hours_since_last_update {
      type: number
      label: "Hours since last update"
      group_label: "Time since last update"
      value_format: "0.0"
      sql: datediff('minute', greatest(${last_field_update_date_raw},${last_comment_date_raw}), CURRENT_TIMESTAMP::TIMESTAMP)/60 ;;
      drill_fields: [issue_detail*]
      description: "Hours since last issue update - last field update or comment. This field mimics the last update timestamp indicated in the ticket."
    }

    dimension: days_since_last_update {
      type: number
      label: "Days since last update"
      group_label: "Time since last update"
      value_format: "0.0"
      sql: datediff('hour', coalesce(greatest(${last_field_update_date_raw},${last_comment_date_raw}), ${created_at_raw}) , CURRENT_TIMESTAMP::TIMESTAMP)/24 ;;
      drill_fields: [issue_detail*]
      description: "Days since last issue update - last field update or comment. This field mimics the last update timestamp indicated in the ticket."
    }

    measure: avg_hours_since_last_update {
      type: average
      label: "Avg hours since last update"
      group_label: "Time since last update"
      value_format: "0.0"
      sql: ${hours_since_last_update} ;;
      drill_fields: [issue_detail*]
      description: "Average hours elapsed since the last update in Issue(last field update or comment)"
    }

    measure: median_hours_since_last_update {
      type: number
      label: "Median hours since last update"
      group_label: "Time since last update"
      value_format: "0.0"
      sql: median(${hours_since_last_update}) ;;
      drill_fields: [issue_detail*]
      description: "Median hours elapsed since the last update in Issue(last field update or comment)"
    }

    measure: avg_days_since_last_update {
      type: average
      label: "Avg days since last update"
      group_label: "Time since last update"
      value_format: "0.0"
      sql: ${days_since_last_update} ;;
      drill_fields: [issue_detail*]
      description: "Average days elapsed since the last update in Issue(last field update or comment)"
    }

    measure: median_days_since_last_update {
      type: number
      label: "Median days since last update"
      group_label: "Time since last update"
      value_format: "0.0"
      sql: median(${days_since_last_update}) ;;
      drill_fields: [issue_detail*]
      description: "Median days elapsed since the last update in Issue(last field update or comment)"
    }


      ### TIME FROM New TO Compliance Release Date ###


    measure: avg_days_between_created_and_compliance_release {
      type: average
      label: "Average days from Created to Compliance Release"
      group_label: "Time from Created & Compliance Release"
      value_format: "0.0"
      sql: iff(${days_time_from_created_to_compliance_release_date} < 0, 0, ${days_time_from_created_to_compliance_release_date})  ;;
      drill_fields: [issue_detail*]
      description: "Average days elapsed between the ticket was created and the indicated Compliance Release Date. If the Compliance Release Date is previous to the Create Date, the time is considered as 0 days"
    }

    measure: median_days_between_created_and_compliance_release {
      type: number
      label: "Median days from Created to Compliance Release"
      group_label: "Time from Created to Compliance Release"
      value_format: "0.0"
      sql: median(${days_time_from_created_to_compliance_release_date}) ;;
      drill_fields: [issue_detail*]
      description: "Median days elapsed between the ticket was created and the indicated Compliance Release Date. If the Compliance Release Date is previous to the Create Date, the time is considered as 0 days"
    }

    measure: latest_issue_created_date {
      label: "Latest Issue Created Date - USE WITH CARE"
      type: date
      sql: max(${created_at_date}) ;;
      drill_fields: [issue_detail*]
      description: "Date that the latest issue was created. Use with care, it will display the latest date that an issue was created given the current filters and dimensions applied."
    }

#}

#}



################################
# DUMMY MEASURES FOR DRILL DOWN #
################################

#{

  measure: ea_redlining_drill_down {
    drill_fields: [ea_redlining_detail*]
    hidden:yes
    sql: 1=1 ;;
    description: "This measure is used for drilling down into detailed information regarding EA redlining tasks. It is hidden from direct view and acts as a helper measure to facilitate detailed analysis through drill-down fields."
  }

  measure: HRX_daily_tasks {
    drill_fields: [hrx_daily_tasks_details*]
    hidden:yes
    sql: 1=1 ;;
    description: "This measure is used for drilling down into detailed information regarding HRX daily tasks. It is hidden from direct view and serves as a helper measure to support detailed analysis through drill-down fields."
  }

  measure: gsc_transfer_tasks {
    drill_fields: [gsc_tasks_transfer_details*]
    hidden:yes
    sql: 1=1 ;;
    description: "This measure is used for drilling down into detailed information regarding GSC tasks. It is hidden from direct view and serves as a helper measure to support detailed analysis through drill-down fields."
  }

#}

################################
#  GTM Compliance MEASURES    #
################################

#{

  measure: count_gtm_successful_releases{
    type: count_distinct
    label: "Successful Releases"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_successful_compliance} = 'Compliant' then ${issue_key} end;;
    description: "Count the total successful GTM releases. We define a successful release which was compliant on the 3 criteria - Product SLA, Product JIRA Governance and Stakeholder JIRA Governance categories."
    filters: {
      field: gtm_successful_compliance
      value: "Compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_releases_in_progress{
    type: count_distinct
    label: "GTM Releases In Progress"
    group_label: "GTM"
    sql: CASE WHEN ${project_key} = 'GTM' and ${status_category} in ('To Do', 'In Progress') then ${issue_key} end;;
    description: "Count GTM releases in progress."
    filters: [status_category: "To Do, Nevada, In Progress"]
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_unsuccessful_releases{
    type: count_distinct
    label: "Unsuccessful Releases"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_successful_compliance} = 'Non-compliant' then ${issue_key} end;;
    description: "Count the total Unsuccessful GTM releases. We define an unsuccessful release which was not compliant on any of the 3 criteria - Product SLA, Product JIRA Governance and Stakeholder JIRA Governance categories."
    filters: {
      field: gtm_successful_compliance
      value: "Non-compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: sum_successful_and_unsuccessful_gtm_releases{
    type: number
    label: "Successful and Unsuccessful Releases"
    group_label: "GTM"
    sql: nullif(${count_gtm_successful_releases} + ${count_gtm_unsuccessful_releases},0);;
    description: "The total successful and unsuccessful releases."
  }

  measure: count_gtm_successful_releases_ratio{
    type: number
    value_format: "0.0%"
    label: "Successful Releases - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_successful_releases} / ${sum_successful_and_unsuccessful_gtm_releases};;
    description: "Ratio between the successful and total GTM releases"
    drill_fields: [issue_detail*]
  }

#}

########################
#  GTM SLAs MEASURES   #
########################

#{

  measure: count_gtm_product_sla_compliant{
    type: count_distinct
    label: "Product SLA Compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_product_sla_compliance} = 'Compliant' then ${issue_key} end;;
    description: "Count the total compliant Product SLA compliant GTM Epics."
    filters: {
      field: gtm_product_sla_compliance
      value: "Compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_product_sla_non_compliant{
    type: count_distinct
    label: "Product SLA Non-compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_product_sla_compliance} = 'Non-compliant' then ${issue_key} end;;
    description: "Count the total NON compliant Product SLA compliant GTM Epics."
    filters: {
      field: gtm_product_sla_compliance
      value: "Non-compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_product_sla_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Product SLA Compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_product_sla_compliant} / ${count};;
    description: "Ratio between the GTM Product SLA compliant and total releases"
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_product_sla_non_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Product SLA Non-compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_product_sla_non_compliant} / ${count};;
    description: "Ratio between the GTM Product SLA NON compliant and total releases"
    drill_fields: [issue_detail*]
  }

#}

#####################################
#  GTM Product Governance MEASURES   #
####################################

#{

  measure: count_gtm_stakeholder_governance_compliant{
    type: count_distinct
    label: "Stakeholder Governance Compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_stakeholder_governance_closed_tickets} = 'Compliant' then ${issue_key} end;;
    description: "Count the total compliant Stakeholder Governance compliant GTM Epics."
    filters: {
      field: gtm_stakeholder_governance_closed_tickets
      value: "Compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_stakeholder_governance_non_compliant{
    type: count_distinct
    label: "Stakeholder Governance Non-Compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_stakeholder_governance_closed_tickets} = 'Non-compliant' then ${issue_key} end;;
    description: "Count the total NON compliant Stakeholder Governance compliant GTM Epics."
    filters: {
      field: gtm_stakeholder_governance_closed_tickets
      value: "Non-compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_stakeholder_governance_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Stakeholder Governance Compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_stakeholder_governance_compliant} / ${count};;
    description: "Ratio between the GTM Stakeholder Governance compliant and total releases"
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_stakeholder_governance_non_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Stakeholder Governance Non-compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_stakeholder_governance_non_compliant} / ${count};;
    description: "Ratio between the GTM Stakeholder Governance NON compliant and total releases"
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_stakeholder_governance_team_level_compliant{
    type: count_distinct
    label: "Stakeholder Governance Team level - Compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_stakeholder_governance_team_level_compliance} = 'Compliant' then ${issue_key} end;;
    description: "Count the total compliant Stakeholder Governance tickets per GTM release."
    filters: {
      field: gtm_stakeholder_governance_team_level_compliance
      value: "Compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_stakeholder_governance_team_level_non_compliant{
    type: count_distinct
    label: "Stakeholder Governance Team Level - Non-Compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_stakeholder_governance_team_level_compliance} = 'Non-compliant' then ${issue_key} end;;
    description: "Count the total NON compliant Stakeholder Governance tickets per GTM release."
    filters: {
      field: gtm_stakeholder_governance_team_level_compliance
      value: "Non-compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_stakeholder_governance_team_level_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Stakeholder Governance Team Level Compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_stakeholder_governance_team_level_compliant} / ${count};;
    description: "Ratio between the GTM Stakeholder Governance compliant tickets and the total GTM stakeholder tickets"
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_stakeholder_governance_team_level_non_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Stakeholder Governance Team Level Non-compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_stakeholder_governance_team_level_non_compliant} / ${count};;
    description: "Ratio between the GTM Stakeholder Governance NON compliant tickets and the total GTM stakeholder tickets"
    drill_fields: [issue_detail*]
  }


  measure: count_gtm_product_jira_governance_compliant{
    type: count_distinct
    label: "Product JIRA Governance Compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_product_governance_compliance} = 'Compliant' then ${issue_key} end;;
    description: "Count the total compliant Product JIRA Governance compliant GTM Epics."
    filters: {
      field: gtm_product_governance_compliance
      value: "Compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_product_jira_governance_non_compliant{
    type: count_distinct
    label: "Product JIRA Governance Non-compliant"
    group_label: "GTM"
    sql: CASE WHEN ${gtm_product_governance_compliance} = 'Non-compliant' then ${issue_key} end;;
    description: "Count the total compliant Product JIRA Governance NON compliant GTM Epics."
    filters: {
      field: gtm_product_governance_compliance
      value: "Non-compliant"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_product_jira_governance_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Product JIRA Governance Compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_product_jira_governance_compliant} / ${count};;
    description: "Ratio between the GTM Product JIRA Governance compliant and total releases"
    drill_fields: [issue_detail*]
  }

  measure: count_gtm_product_jira_governance_non_compliant_ratio{
    type: number
    value_format: "0.0%"
    label: "Product JIRA Governance Non-compliant - Ratio %"
    group_label: "GTM"
    sql: ${count_gtm_product_jira_governance_non_compliant} / ${count};;
    description: "Ratio between the GTM Product JIRA Governance NON compliant and total releases"
    drill_fields: [issue_detail*]
  }


#}

################################
#  OSHD L3  MEASURES           #
################################

#{

  measure: count_oshd_l3_processing_time_sla_breached{
    type: count_distinct
    label: "OSHD - L3 Processing time SLA breached"
    sql: ${issue_key};;
    filters: [jira_slas.sla_name: "L3 Processing Time", jira_slas.is_sla_breached: "Yes"]
    drill_fields: [issue_detail*]
    description: "Count the distinct OSHD tickets for which the L3 processing time was breached"
  }

  measure: count_oshd_l3_processing_time_sla_not_breached{
    type: count_distinct
    label: "OSHD - L3 Processing time SLA NOT breached"
    sql: ${issue_key};;
    filters: [jira_slas.sla_name: "L3 Processing Time", jira_slas.is_sla_breached: "No"]
    drill_fields: [issue_detail*]
    description: "Count the distinct OSHD tickets for which the L3 processing time was NOT breached"
  }

  measure: l3_processing_time_sla_breached_ratio{
    type: number
    value_format: "0.0%"
    label: "OSHD - L3 Processing time SLA breached - Ratio %"
    sql: ${count_oshd_l3_processing_time_sla_breached} / ${count};;
    drill_fields: [issue_detail*]
    description: "Ratio between the OSHD L3 processing time SLA breached and total L3 ticket"
  }

  measure: count_oshd_l3_total_handling_time_sla_breached{
    type: count_distinct
    label: "OSHD - L3 Total Handling Time SLA breached"
    sql: ${issue_key};;
    filters: [jira_slas.sla_name: "L3 Total Handling Time", jira_slas.is_sla_breached: "Yes"]
    drill_fields: [issue_detail*]
    description: "Count the distinct OSHD tickets for which the L3 Total Handling time was breached"
  }

  measure: count_oshd_l3_total_handling_time_sla_not_breached{
    type: count_distinct
    label: "OSHD - L3 Total Handling Time SLA NOT breached"
    sql: ${issue_key};;
    filters: [jira_slas.sla_name: "L3 Total Handling Time", jira_slas.is_sla_breached: "No"]
    drill_fields: [issue_detail*]
    description: "Count the distinct OSHD tickets for which the L3 Total Handling Time was NOT breached"
  }

  measure: l3_total_handling_time_sla_breached_ratio{
    type: number
    value_format: "0.0%"
    label: "OSHD - L3 Total Handling Time SLA breached - Ratio %"
    sql: ${count_oshd_l3_total_handling_time_sla_breached} / ${count};;
    drill_fields: [issue_detail*]
    description: "Ratio between the OSHD L3 Total Handling time SLA breached and total L3 ticket"
  }

#}

#################################
#--Product Feedback DIMENSIONS--#
#################################

#{

  dimension: is_pf {
    group_label: "Product Feedback"
    label: "Is PF Project"
    type: yesno
    sql: iff(lower(${issue_key}) like 'pf-%', true, false);;
    description: "Flag indicating whether or not the issue is Product Feedback."
  }

  dimension: is_pf_resolution_delivered {
    group_label: "Product Feedback"
    label: "Is PF Resolution Delivered"
    type: yesno
    sql: iff(${resolved_at_date} is not null and lower(${status_name}) in ('complete - item delivered', 'done - waiting for the sign off', 'done', 'complete - customer informed'), true, false) ;;
    description: "Flag indicating whether or not the Product Feedback was taken into account and delivered."
  }

  dimension: is_pf_resolution_declined_cancelled {
    group_label: "Product Feedback"
    label: "Is PF Resolution Declined / Cancelled"
    type: yesno
    sql: iff(${resolved_at_date} is not null and lower(${status_name}) in ('declined', 'canceled'), true, false);;
    description: "Flag indicating whether or not the Product Feedback was taken into account and declined / cancelled."
  }

#}

################################
#  Product Feedback MEASURES   #
################################

#{
  measure: count_product_feedback_initial_product_review_breached{
    type: count_distinct
    group_label: "Product Feedback"
    label: "Product Feedback - Initial Product Review - SLA breached"
    sql: CASE WHEN ${jira_slas.sla_name} = 'Initial product review' and ${jira_slas.is_sla_breached} = 'Yes' then ${issue_key} end;;
    filters: [jira_slas.sla_name: "Initial product review", jira_slas.is_sla_breached: "Yes"]
    drill_fields: [issue_detail*]
    description: "Count the distinct Product feedback tickets for which the initial product review was breached"
  }

  measure: count_product_feedback_initial_product_review_not_breached{
    type: count_distinct
    group_label: "Product Feedback"
    label: "Product Feedback - Initial Product Review - SLA NOT breached"
    sql: CASE WHEN ${jira_slas.sla_name} = 'Initial product review' and ${jira_slas.is_sla_breached} = 'No' then ${issue_key} end;;
    filters: [jira_slas.sla_name: "Initial product review", jira_slas.is_sla_breached: "No"]
    drill_fields: [issue_detail*]
    description: "Count the distinct Product feedback tickets for which the initial product review was NOT breached"
  }

  measure: product_feedback_initial_product_review_sla_not_breached_ratio{
    type: number
    value_format: "0.0%"
    group_label: "Product Feedback"
    label: "Product Feedback - Initial Product Review SLA NOT breached - Ratio %"
    sql: ${count_product_feedback_initial_product_review_not_breached} / ${count};;
    drill_fields: [issue_detail*]
    description: "Ratio between the Initial Product Review SLA tickets which were not breached and total tickets"
  }

  measure: product_feedback_initial_product_review_sla_breached_ratio{
    type: number
    value_format: "0.0%"
    group_label: "Product Feedback"
    label: "Product Feedback - Initial Product Review SLA breached - Ratio %"
    sql: ${count_product_feedback_initial_product_review_breached} / ${count};;
    drill_fields: [issue_detail*]
    description: "Ratio between the breached Initial Product Review SLA tickets and total tickets"
  }

  measure: count_product_feedback_requestor_response_time_not_breached{
    type: count_distinct
    group_label: "Product Feedback"
    label: "Product Feedback - PF reqestor response time - SLA NOT breached"
    sql: CASE WHEN ${jira_slas.sla_name} = 'PF reqestor response time' and ${jira_slas.is_sla_breached} = 'No' then ${issue_key} end;;
    filters: [jira_slas.sla_name: "PF reqestor response time", jira_slas.is_sla_breached: "No"]
    drill_fields: [issue_detail*]
    description: "Count the distinct Product feedback tickets for which the PF reqestor response time was NOT breached"
  }

  measure: product_feedback_requestor_response_time_not_breached_ratio{
    type: number
    value_format: "0.0%"
    group_label: "Product Feedback"
    label: "Product Feedback - PF reqestor response time - Ratio %"
    sql: ${count_product_feedback_requestor_response_time_not_breached} / ${count};;
    drill_fields: [issue_detail*]
    description: "Ratio between the PF reqestor response time SLA tickets which were not breached and total tickets"
  }

  measure: count_closing_feedback_loop_with_client_not_breached{
    type: count_distinct
    group_label: "Product Feedback"
    label: "Product Feedback - Closing feedback loop with client - SLA NOT breached"
    sql: CASE WHEN ${jira_slas.sla_name} = 'Closing feedback loop with client' and ${jira_slas.is_sla_breached} = 'No' then ${issue_key} end;;
    filters: [jira_slas.sla_name: "Closing feedback loop with client", jira_slas.is_sla_breached: "No"]
    drill_fields: [issue_detail*]
    description: "Count the distinct Product feedback tickets for which the PF reqestor response time was NOT breached"
  }

  measure: count_closing_feedback_loop_with_client_not_breached_ratio{
    type: number
    value_format: "0.0%"
    group_label: "Product Feedback"
    label: "Product Feedback - Closing feedback loop with client - Ratio %"
    sql: ${count_closing_feedback_loop_with_client_not_breached} / ${count};;
    drill_fields: [issue_detail*]
    description: "Ratio between the Closing feedback loop with client SLA tickets which were not breached and total tickets"
  }

  measure: count_status_completed_customer_informed {
    group_label: "Product Feedback"
    type: count
    filters: [status_name: "Complete - customer informed"]
    drill_fields: [issue_detail*]
    description: "Total Issues with status = 'Complete - customer informed'"
  }

  measure: count_status_completed_item_delivered {
    group_label: "Product Feedback"
    type: count
    filters: [status_name: "Complete - Item delivered"]
    drill_fields: [issue_detail*]
    description: "Total Issues with status = 'Complete - Item delivered'"
  }

  measure: count_status_declined {
    group_label: "Product Feedback"
    type: count
    filters: [status_name: "Declined"]
    drill_fields: [issue_detail*]
    description: "Total Issues with status = 'Declined'"
  }

  measure: count_status_on_the_roadmap {
    group_label: "Product Feedback"
    type: count_distinct
    sql: case when ${status_name} = 'On the roadmap' and ${due_date_date} <= current_date() then ${issue_id} end ;;
    filters: [status_name: "On the roadmap"]
    drill_fields: [issue_detail*]
    description: "Total Issues with status = 'On the roadmap' and Due Date no later than today"
  }

  measure: count_pf_accepted {
    group_label: "Product Feedback"
    label: "Count PF Accepted"
    type: count
    filters: [is_pf_accepted: "Yes"]
    drill_fields: [issue_detail*]
    description: "All tickets ever on 'On the roadmap' Status with PF Due Date not later than today."
  }

  measure: pct_pf_completion_rate {
    group_label: "Product Feedback"
    label: "% PF Completion Rate"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * (${count_status_completed_customer_informed} + ${count_status_completed_item_delivered})/nullif(${count_status_on_the_roadmap}+${count_status_completed_customer_informed} + ${count_status_completed_item_delivered}, 0) * 100 ;;
    drill_fields: [issue_detail*]
    description: "Percentage of tickets considered completed for Product Feedback Project"
  }

  measure: count_pf_resolution_delivered {
    group_label: "Product Feedback"
    label: "Count PF Resolution Delivered"
    type: count
    filters: [is_pf_resolution_delivered: "Yes"]
    description: "Count of Product Feedback issues that were taken into account and delivered."
  }

  measure: count_pf_resolution_declined_cancelled {
    group_label: "Product Feedback"
    label: "Count PF Resolution Declined / Cancelled"
    type: count
    filters: [is_pf_resolution_declined_cancelled: "Yes"]
    description: "Count of Product Feedback issues that were taken into account and declined / cancelled."
  }

#}

################################
#  GSC MEASURES    #
################################

#{
  measure: total_time_saved_in_hours_per_month {
    label: "GSC Time Saved in Hours per Month Total"
    group_label: "GSC"
    type: sum
    value_format: "0.0"
    sql: ${customfield_14746_gsc_total_time_saved_in_hours_per_month} ;;
    description: "How much time the save in hours per month"
    drill_fields: [issue_detail*, total_time_saved_in_hours_per_month]
  }

  measure: avg_time_saved_in_hours_per_month {
    label: "GSC Time Saved in Hours per Month AVG"
    group_label: "GSC"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${customfield_14746_gsc_total_time_saved_in_hours_per_month} ;;
    drill_fields: [issue_detail*, avg_time_saved_in_hours_per_month]
    description: "Average time the save in hours per month"
  }

  measure: total_estimate_volumes_per_week_month {
    label: "GSC Estimate Volumes per Week/Month Total"
    group_label: "GSC"
    type: sum
    value_format: "0.0"
    sql: ${customfield_11319_gsc_estimate_volumes_per_week_month} ;;
    description: "Total Estimate Volumes per Week/Month"
    drill_fields: [issue_detail*]
  }

  measure: avg_estimate_volumes_per_week_month {
    label: "GSC Estimate Volumes per Week/Month AVG"
    group_label: "GSC"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${customfield_11319_gsc_estimate_volumes_per_week_month} ;;
    drill_fields: [issue_detail*]
    description: "Average Estimate Volumes per Week/Month"
  }

  measure: gsc_total_prms_per_country {
    label: "GSC Total PRMs x Country"
    group_label: "GSC"
    type: average
    sql: ${total_prms_per_country} ;;
    description: "Indicates the total number of PRMs assigned to the employment country"
  }


  measure: gsc_prms_hs_saved_target_per_country {
    label: "GSC PRMs Saved Hs Target"
    group_label: "GSC"
    type: number
    sql: (avg(${total_prms_per_country}) * 3) ;;
    description: "Indicates the total number of PRMs assigned to the employment country mutiplied per their individual 3Hs target"
  }

  measure: prms_hs_saved_target_vs_actual {
    label: "GSC PRMs Saved Hs Diff (Target vs Actuals)"
    group_label: "GSC"
    type: number
    sql: (sum(${customfield_14746_gsc_total_time_saved_in_hours_per_month}) - (avg(${total_prms_per_country}) * 3)) ;;
    drill_fields: [issue_detail*, total_time_saved_in_hours_per_month, total_prms_per_country, gsc_prms_hs_saved_target_per_country]
    description: "Indicates the total number of PRMs assigned to the employment country mutiplied per their individual 3Hs target"
  }

#}

################################
#  GLOBAL MOBILITY MEASURES    #
################################

#{

  measure: count_qualified_leads {
    group_label: "GM Measures"
    type: sum
    sql:
    case
      when ${status_name} in ('Visa To Do', 'Solved', 'Done') then 1
      else 0
    end ;;
    drill_fields: [issue_detail*]
    description: "Counts when status in ('Visa To Do', 'Solved', 'Done')"
  }

################################
#  Data Team MEASURES     #
################################

  measure: total_hours_spent_on_ticket {
    group_label: "Data Team"
    label: "Total Hours spent on ticket"
    type: sum
    value_format: "0.0"
    sql: round(${TABLE}.timespent_on_ticket/60/60,1) ;;
    description: "How much time the assignee spent working on this ticket in hours"
    drill_fields: [issue_detail*]
  }


  measure: average_hours_spent_on_ticket {
    group_label: "Data Team"
    label: "Average Hours spent on ticket"
    type: average
    value_format: "0.0"
    sql: round(${TABLE}.timespent_on_ticket/60/60,1) ;;
    description: "How much time the assignee spent working on this ticket in hours on average per ticket"
    drill_fields: [issue_detail*]
  }

#}

################################
#  EOR COMPLIANCE CUSTOM      #
################################

#{

  dimension: ec_due_dates_combined {
    group_label: "EOR Compliance Team"
    hidden: yes
    type: date
    sql: coalesce(${ec_kt_due_date},  ${ec_cfm_due_date}, ${ec_prm_due_date}, ${ec_legal_due_date}, ${ec_hrx_due_date});;
    description: "Custom dimensions coalescing all due dates in tickets"
  }


  dimension_group: ec_kt_time_remaining_till_due_date {
    group_label: "EOR Compliance Team"
    label: "remaining till KT Due Date"
    type: duration
    intervals: [hour,day]
    sql_start: current_timestamp();;
    sql_end: ${ec_kt_due_date};;
    description: "Time calculation until KT Due Date/SLA"
  }

  dimension_group: ec_cfm_time_remaining_till_due_date {
    group_label: "EOR Compliance Team"
    label: "remaining till CFM Due Date"
    type: duration
    intervals: [hour,day]
    sql_start: current_timestamp();;
    sql_end: ${ec_cfm_due_date};;
    description: "Time calculation until KT Due Date/SLA"
  }

  dimension_group: ec_prm_time_remaining_till_due_date {
    group_label: "EOR Compliance Team"
    label: "remaining till PRM Due Date"
    type: duration
    intervals: [hour,day]
    sql_start: current_timestamp();;
    sql_end: ${ec_prm_due_date};;
    description: "Time calculation until KT Due Date/SLA"
  }

  dimension_group: ec_legal_time_remaining_till_due_date {
    group_label: "EOR Compliance Team"
    label: "remaining till Legal Due Date"
    type: duration
    intervals: [hour,day]
    sql_start: current_timestamp();;
    sql_end: ${ec_legal_due_date};;
    description: "Time calculation until Legal Due Date/SLA"
  }

  dimension_group: ec_hrx_time_remaining_till_due_date {
    group_label: "EOR Compliance Team"
    label: "remaining till HRX Due Date"
    type: duration
    intervals: [hour,day]
    sql_start: current_timestamp();;
    sql_end: ${ec_hrx_due_date};;
    description: "Time calculation until HRX Due Date/SLA"
  }

  dimension: ec_kt_due_date_in_risk {
    group_label: "EOR Compliance Team"
    label: "Is KT in risk?"
    type: yesno
    sql: datediff('minute', ${ec_kt_due_date}, current_timestamp()) / 60 between -24 and 0 and ${status_name} = 'Knowledge Review';;
    description: "True if in risk of KT SLA breach (24 hs for the “Due date” set in Jira)"
  }

  dimension: ec_cfm_due_date_in_risk {
    group_label: "EOR Compliance Team"
    label: "Is CFM in risk?"
    type: yesno
    sql: datediff('minute', ${ec_cfm_due_date}, current_timestamp()) / 60 between -24 and 0 and ${status_name} = 'CFM Review';;
    description: "True if in risk of CFM SLA breach (24 hs for the “Due date” set in Jira)"
  }

  dimension: ec_prm_due_date_in_risk {
    group_label: "EOR Compliance Team"
    label: "Is PRM in risk?"
    type: yesno
    sql: datediff('minute', ${ec_prm_due_date}, current_timestamp()) / 60 between -24 and 0 and ${status_name} = 'Payroll Review';;
    description: "True if in risk of CFM SLA breach (24 hs for the “Due date” set in Jira)"
  }

  dimension: ec_legal_due_date_in_risk {
    group_label: "EOR Compliance Team"
    label: "Is Legal in risk?"
    type: yesno
    sql: datediff('minute', ${ec_legal_due_date}, current_timestamp()) / 60 between -24 and 0 and ${status_name} = 'Legal Review' ;;
    description: "True if in risk of Legal SLA breach (24 hs for the “Due date” set in Jira)"
  }

  dimension: ec_hrx_due_date_in_risk {
    group_label: "EOR Compliance Team"
    label: "Is HRX in risk?"
    type: yesno
    sql: datediff('minute', ${ec_hrx_due_date}, current_timestamp()) / 60 between -24 and 0 and ${status_name} = 'HRX Review';;
    description: "True if in risk of HRX SLA breach (24 hs for the “Due date” set in Jira)"
  }

  dimension: ec_any_due_date_in_risk {
    group_label: "EOR Compliance Team"
    label: "Is any team in risk?"
    type: yesno
    sql:  ${ec_kt_due_date_in_risk} = 'Yes' or
          ${ec_cfm_due_date_in_risk} = 'Yes' or
          ${ec_prm_due_date_in_risk} = 'Yes' or
          ${ec_legal_due_date_in_risk} = 'Yes' or
          ${ec_hrx_due_date_in_risk} = 'Yes';;
    description: "True if in any team is in risk of SLA breach (24 hs for the “Due date” set in Jira)"
  }

  dimension: ec_team_due_date_in_risk {
    group_label: "EOR Compliance Team"
    label: "In Risk Team"
    type: string
    sql:
        case
          when ${ec_kt_due_date_in_risk} = 'Yes' then 'KT'
          when ${ec_cfm_due_date_in_risk} = 'Yes' then 'CFM'
          when ${ec_prm_due_date_in_risk} = 'Yes' then 'PRM'
          when ${ec_legal_due_date_in_risk} = 'Yes' then 'Legal'
          when ${ec_hrx_due_date_in_risk} = 'Yes' then 'HRX'
        end;;
    description: "Indicates what team is in risk of SLA breach (24 hs for the “Due date” set in Jira)"
  }


  dimension: ec_kt_due_date_breached {
    group_label: "EOR Compliance Team"
    label: "Is KT breached?"
    type: yesno
    sql: datediff('minute', ${ec_kt_due_date}, current_timestamp()) / 60 > 0 and ${status_name} = 'Knowledge Review';;
    description: "True if KT SLA breached (“Due date” set in Jira)"
  }

  dimension: ec_cfm_due_date_breached {
    group_label: "EOR Compliance Team"
    label: "Is CFM breached?"
    type: yesno
    sql: datediff('minute', ${ec_cfm_due_date}, current_timestamp()) / 60 > 0 and ${status_name} = 'CFM Review' ;;
    description: "True if CFM SLA breached (“Due date” set in Jira)"
  }

  dimension: ec_prm_due_date_breached {
    group_label: "EOR Compliance Team"
    label: "Is PRM breached?"
    type: yesno
    sql: datediff('minute', ${ec_prm_due_date}, current_timestamp()) / 60 > 0 and ${status_name} = 'PRM Review';;
    description: "True if PRM SLA breached (“Due date” set in Jira)"
  }

  dimension: ec_legal_due_date_breached {
    group_label: "EOR Compliance Team"
    label: "Is Legal breached?"
    type: yesno
    sql: datediff('minute', ${ec_legal_due_date}, current_timestamp()) / 60 > 0 and ${status_name} = 'Legal Review';;
    description: "True if Legal SLA breached (“Due date” set in Jira)"
  }

  dimension: ec_hrx_due_date_breached {
    group_label: "EOR Compliance Team"
    label: "Is HRX breached?"
    type: yesno
    sql: datediff('minute', ${ec_hrx_due_date}, current_timestamp()) / 60 > 0 and ${status_name} = 'HRX Review';;
    description: "True if HRX SLA breached (“Due date” set in Jira)"
  }

  dimension: ec_any_due_date_breached {
    group_label: "EOR Compliance Team"
    label: "Is any team SLA breached?"
    type: yesno
    sql:  ${ec_kt_due_date_breached} = 'Yes' or
          ${ec_cfm_due_date_breached} = 'Yes' or
          ${ec_prm_due_date_breached} = 'Yes' or
          ${ec_legal_due_date_breached} = 'Yes' or
          ${ec_hrx_due_date_breached} = 'Yes';;
    description: "True if in any team SLA breached (“Due date” set in Jira)"
  }

  dimension: ec_team_due_date_breached {
    group_label: "EOR Compliance Team"
    label: "Breached Team"
    type: string
    sql:
        case
          when ${ec_kt_due_date_breached} = 'Yes' then 'KT'
          when ${ec_cfm_due_date_breached} = 'Yes' then 'CFM'
          when ${ec_prm_due_date_breached} = 'Yes' then 'PRM'
          when ${ec_legal_due_date_breached} = 'Yes' then 'Legal'
          when ${ec_hrx_due_date_breached} = 'Yes' then 'HRX'
        end;;
    description: "Indicates what team has breached SLA breach (“Due date” set in Jira)"
  }

################################
#  Issue Log     #
################################

  dimension: is_onboarding_escalation_delayed{
    group_label: "Issue Log"
    label: "Is Onboarding Escalation Delayed?"
    type: yesno
    sql:  ${customfield_16783_link_to_onboarding_escalation} is not null;;
    description: "True if the Onboarding Escalation got delayed. On Boarding Escalation Link is not null"
  }

  measure: count_onbarding_escalation_delayed {
    type: count
    label: "Count Onboarding Escalations Delayed"
    group_label: "Issue Log"
    filters: [is_onboarding_escalation_delayed: "Yes"]
    drill_fields: [issue_detail*]
    description: "Count of Onboarding Escalation delayed. When the Escalation Link is not null"
  }

  measure: count_onbarding_escalation_on_time {
    type: count
    label: "Count Onboarding Escalations On Time"
    group_label: "Issue Log"
    filters: [is_onboarding_escalation_delayed: "No"]
    drill_fields: [issue_detail*]
    description: "Count of Onboarding Escalation On Time. When the Escalation Link is null"
  }

  measure: pct_onboarding_escalations_delayed {
    label: "% Onboarding Escalations Delayed"
    group_label: "Issue Log"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_onbarding_escalation_delayed}/nullif(${count},0) * 100 ;;
    drill_fields: [issue_detail*]
    description: "Percentage of Onboarding Escalation delayed. When the Escalation Link is not null"
  }

  measure: pct_onboarding_escalations_on_time {
    label: "% Onboarding Escalations On Time"
    group_label: "Issue Log"
    value_format: "0.00\%"
    type: number
    sql: 1.00 * ${count_onbarding_escalation_on_time}/nullif(${count},0) * 100 ;;
    drill_fields: [issue_detail*]
    description: "Percentage of Onboarding Escalation On Time. When the Escalation Link is null"
  }

  measure: avg_escalation_qa_final_score {
    label: "Escalation QA Final Score AVG"
    group_label: "Issue Log - Onboarding"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${customfield_16784_onboarding_escalation_qa_final_score} ;;
    drill_fields: [issue_detail*]
    description: "Average QA Final Score for escalations"
  }

  measure: days_open_or_resolved_p90 {
    type: percentile
    percentile: 90
    sql: ${days_open_or_resolved} ;;
  }

  measure: days_open_or_resolved_p90 {
    type: percentile
    percentile: 75
    sql: ${days_open_or_resolved} ;;
  }
#}

############
#  CSAT.
############

  dimension: customfield_10089_satisfaction_category {
    label: "Satisfaction (CSAT) Category"
    group_label: "Satisfaction (CSAT)"
    type: string
    sql:
      CASE
        WHEN ${customfield_10089_satisfaction_rating} IN (1,2) THEN 'Negative'
        WHEN ${customfield_10089_satisfaction_rating} = 3 THEN 'Neutral'
        WHEN ${customfield_10089_satisfaction_rating} IN (4,5) THEN 'Positive'
        ELSE 'Unknown'
      END ;;
    description: "Categorizes the CSAT score into Negative (1,2), Neutral (3), and Positive (4,5)."
  }

  measure: avg_satisfaction_rating{
    label: "CSAT Score Average"
    group_label: "Satisfaction (CSAT)"
    type: average
    value_format: "0.0"
    sql: ${customfield_10089_satisfaction_rating};;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Average CSAT score"
  }

  measure: negative_count_csat {
    label: "Negative CSAT #"
    group_label: "Satisfaction (CSAT)"
    type: count_distinct
    sql: CASE WHEN ${customfield_10089_satisfaction_category} = 'Negative' THEN ${issue_id} ELSE NULL END ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Counts the number of negative (1,2) CSAT responses."
  }

  measure: neutral_count_csat {
    label: "Neutral CSAT #"
    group_label: "Satisfaction (CSAT)"
    type: count_distinct
    sql: CASE WHEN ${customfield_10089_satisfaction_category} = 'Neutral' THEN ${issue_id} ELSE NULL END ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Counts the number of neutral (3) CSAT responses."
  }

  measure: positive_count_csat {
    label: "Positive CSAT #"
    group_label: "Satisfaction (CSAT)"
    type: count_distinct
    sql: CASE WHEN ${customfield_10089_satisfaction_category} = 'Positive' THEN ${issue_id} ELSE NULL END ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Counts the number of positive (4,5) CSAT responses."
  }

  measure: non_positive_count_csat {
    label: "Non-Positive CSAT #"
    group_label: "Satisfaction (CSAT)"
    type: count_distinct
    sql: CASE WHEN ${customfield_10089_satisfaction_category} IN ('Negative', 'Neutral') THEN ${issue_id} ELSE NULL END ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Counts the number of non-positive (1,2,3) CSAT responses."
  }

  measure: total_responses_csat {
    label: "CSAT Responses #"
    group_label: "Satisfaction (CSAT)"
    type: count_distinct
    sql: case when ${customfield_10089_satisfaction_category} IN ('Negative', 'Neutral', 'Positive') then ${issue_id} end ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Counts the total number of CSAT responses."
  }

  measure: pct_negative_csat {
    label: "Negative CSAT %"
    group_label: "Satisfaction (CSAT)"
    type: number
    value_format: "0.0%"
    sql: ${negative_count_csat}/ nullif(${total_responses_csat},0) ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Calculates the percentage of negative (1,2) CSAT responses."
  }

  measure: pct_neutral_csat {
    label: "Neutral CSAT %"
    group_label: "Satisfaction (CSAT)"
    type: number
    value_format: "0.0%"
    sql: ${neutral_count_csat}/ nullif(${total_responses_csat},0) ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Calculates the percentage of neutral (3) CSAT responses."
  }

  measure: pct_positive_csat {
    label: "Positive CSAT %"
    group_label: "Satisfaction (CSAT)"
    type: number
    value_format: "0.0%"
    sql: ${positive_count_csat}/ nullif(${total_responses_csat},0) ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Calculates the percentage of positive (4,5) CSAT responses."
  }

  measure: pct_non_positive_csat {
    label: "Non-Positive CSAT %"
    group_label: "Satisfaction (CSAT)"
    type: number
    value_format: "0.0%"
    sql: ${non_positive_count_csat}/ nullif(${total_responses_csat},0) ;;
    drill_fields: [issue_detail*, customfield_10089_satisfaction_rating]
    description: "Calculates the percentage of non-positive (1,2,3) CSAT responses."
  }

#}

#}

#}

   }

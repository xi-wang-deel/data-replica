view: metrics_engage__bu_product_org_daily {
  sql_table_name:
    -- if dev -- dev_analytics.engage.metrics_engage__bu_product_org_daily
    -- if prod -- analytics.engage.metrics_engage__bu_product_org_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Day that the organization's engage activity occurred"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization identifier"
  }

  dimension: business_unit {
    group_label: "Core Metrics"
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "The business unit to which the organization belongs"
  }

  dimension: primary_product_code {
    group_label: "Core Metrics"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The primary product code of the product. Mapping done via seed (search_keywords_business_units_product_code_mapping)"
  }

  dimension: engage_performance_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_performance_status ;;
    description: "The status of the Deel Engage Performance product for the organization"
  }

  dimension: engage_career_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_career_status ;;
    description: "The status of the Deel Engage Career product for the organization"
  }

  dimension: engage_learning_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_learning_status ;;
    description: "The status of the Deel Engage Learning product for the organization"
  }

  dimension: engage_survey_status {
    group_label: "Status"
    type: string
    html:
    {% if value == 'activated' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'not_yet_activated' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    sql: ${TABLE}.engage_survey_status ;;
    description: "The status of the Deel Engage Survey product for the organization"
  }

  dimension: is_deel_engage_enabled {
    group_label: "Core Metrics"
    type: yesno
    sql: ${TABLE}.is_deel_engage_enabled ;;
    description: "Indicates whether the Deel Engage product is enabled for the organization"
  }

  dimension: count_career_assignments {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_created_career_assignments ;;
    description: "The number of career assignments associated with the organization"
  }

  dimension: count_career_paths {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_paths ;;
    description: "The number of career paths defined for the organization"
  }

  dimension: count_ai_created_career_paths {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_ai_created_career_paths ;;
    description: "The number of AI-created career paths for the organization"
  }

  dimension: count_career_frameworks {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_frameworks ;;
    description: "The number of career frameworks available for the organization"
  }

  dimension: count_career_competencies {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_competencies ;;
    description: "The number of competencies defined (including competency levels, role cards, tags, journeys, events, certificates, and other related entities)"
  }

  dimension: count_career_career_level_resources {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_career_level_resources ;;
    description: "The number of career level resource created"
  }

  dimension: count_learning_journeys {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_learning_journeys ;;
    description: "The number of learning journeys created"
  }

  dimension: count_learning_journeys_ai_generated {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_learning_journeys_ai_generated ;;
    description: "The number of learning journeys created with AI"
  }

  dimension: count_performance_feedback_cycle_reports {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_feedback_cycle_reports ;;
    description: "The number of Performance review cycle reports"
  }

  dimension: count_performance_feedback_cycles {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_feedback_cycles ;;
    description: "The number of performance review cycles"
  }

  dimension: count_performance_goals {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_goals ;;
    description: "The number pf performance goals"
  }

  dimension: count_performance_goal_reports {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_performance_goal_reports ;;
    description: "The number of performance goal reports"
  }

  dimension: count_surveys {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_surveys ;;
    description: "The number of surveys created by the organization"
  }

  dimension: count_surveys_with_descriptions {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_surveys_with_descriptions ;;
    description: "The number of surveys with a description created by the organization"
  }

  dimension: count_surveys_with_attachments {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_surveys_with_attachments ;;
    description: "The number of surveys with a file or url attachment created by the organization"
  }

  dimension: count_survey_submissions {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_survey_submissions ;;
    description: "The number of survey submissions created"
  }

  dimension: count_total_assignments {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_created_total_assignments ;;
    description: "The total number of assignments associated with the organization"
  }

  dimension: count_goal_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_created_goal_assignments ;;
    description: "The number of goal assignments associated with the organization"
  }

  dimension: count_journey_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_created_journey_assignments ;;
    description: "The number of journey assignments associated with the organization"
  }

  dimension: count_survey_assignments {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_created_survey_assignments ;;
    description: "The number of survey assignments associated with the organization"
  }

  dimension: count_review_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_created_review_assignments ;;
    description: "The number of review assignments associated with the organization"
  }

  dimension: count_users_created_career_paths {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_users_created_career_paths ;;
    description: "The number of users who created career paths for the organization"
  }

  dimension: count_users_requested_ai_created_career_paths {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_users_requested_ai_created_career_paths ;;
    description: "The number of users who requested AI-created career paths for the organization"
  }

  dimension: count_ai_created_career_development_plan {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_ai_created_career_development_plan ;;
    description: "The number of AI-created development plans for the organization"
  }

  dimension: count_ai_created_career_competencies {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_ai_created_career_competencies ;;
    description: "The number of AI-created career competencies for the organization"
  }

  dimension: count_users_created_career_frameworks {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_users_created_career_frameworks ;;
    description: "The number of users who created career frameworks available for the organization"
  }

  dimension: count_users_created_career_competencies {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_users_created_career_competencies ;;
    description: "The number of users who created career competencies"
  }

  dimension: count_career_development_plans {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_career_development_plans ;;
    description: "The number of career development plans for the organization"
  }

  dimension: count_users_assigned_career_development_plans {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_users_assigned_career_development_plans ;;
    description: "The number of users who created career development plans"
  }

  dimension: count_users_created_learning_journeys {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_users_created_learning_journeys ;;
    description: "The number of users who created journeys for the organization"
  }

  dimension: count_users_requested_ai_created_learning_journeys {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_users_requested_ai_created_learning_journeys ;;
    description: "The number of users who requested AI-created journeys for the organization"
  }

  dimension: count_users_created_goals {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_created_goals ;;
    description: "The number of users who created goals for the organization"
  }

  dimension: count_users_linked_urls_added_goals {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_linked_urls_added_goals ;;
    description: "The number of users who linked URLs to goals for the organization"
  }

  dimension: count_users_comment_added_goals {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_comment_added_goals ;;
    description: "The number of users who added or updated comments to goals for the organization"
  }

  dimension: count_users_created_goal_cycles {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_created_goal_cycles ;;
    description: "The number of users who created goal cycles for the organization"
  }


  dimension: count_users_created_surveys {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_users_created_surveys ;;
    description: "The number of users who created surveys for the organization"
  }

  dimension: count_users_survey_submissions {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_users_survey_submissions ;;
    description: "The number of users who created surveys submissions for the organization"
  }

  dimension: count_users_approved_feedback {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_approved_feedback ;;
    description: "The distinct count of users who approved any feedback on the given day for the organization."
  }

  dimension: count_users_reviewer_approved_feedback {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_reviewer_approved_feedback ;;
    description: "The distinct count of assigned reviewers who approved feedback on the given day for the organization."
  }

  dimension: count_users_reviewer_rejected_feedback {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_reviewer_rejected_feedback ;;
    description: "The distinct count of assigned reviewers who rejected feedback on the given day for the organization."
  }

  dimension: count_users_shared_feedback {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_shared_feedback ;;
    description: "The distinct count of users who shared feedback on the given day for the organization."
  }

  dimension: count_users_peer_nominated_feedback {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_peer_nominated_feedback ;;
    description: "The distinct count of users who nominated a peer by creating feedback on the given day for the organization."
  }

  dimension: count_users_submitted_feedback {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_submitted_feedback ;;
    description: "The distinct count of users who submitted feedback they were assigned to complete on the given day for the organization."
  }


  dimension: count_users_created_career_assignments {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_users_created_career_assignments ;;
    description: "The count of users who created career assignments on the given day for the organization."
  }

  dimension: count_users_created_goal_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_created_goal_assignments ;;
    description: "The count of users who created goal assignments for the organization."
  }

  dimension: count_users_created_journey_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_users_created_journey_assignments ;;
    description: "The count of users who created learning journey assignments for the organization."
  }

  dimension: count_users_created_survey_assignments {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_users_created_survey_assignments ;;
    description: "The count of users who created survey assignments for the organization."
  }

  dimension: count_users_created_review_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_created_review_assignments ;;
    description: "The count of users who created review assignments for the organization."
  }

  dimension: count_users_created_learning_program_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_users_created_learning_program_assignments ;;
    description: "The total number of unique users who created any type of assignment for the organization"
  }

  dimension: count_users_created_assignments {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_users_created_assignments ;;
    description: "The total number of unique users who created any type of assignment for the organization"
  }

  dimension: count_users_completed_journey_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_users_completed_journey_assignments ;;
    description: "The number of unique users who completed their assigned learning journeys on the reporting date."
  }

  dimension: count_users_completed_learning_program_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_users_completed_learning_program_assignments ;;
    description: "The number of unique users who completed their assigned learning programs on the reporting date."
  }

  dimension: count_users_completed_goal_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_completed_goal_assignments ;;
    description: "The number of unique users who completed their assigned goals on the reporting date."
  }

  dimension: count_users_completed_review_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_users_completed_review_assignments ;;
    description: "The number of unique users who completed their assigned performance reviews on the reporting date."
  }

  dimension: count_users_completed_survey_assignments {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_users_completed_survey_assignments ;;
    description: "The number of unique users who completed their assigned surveys on the reporting date."
  }

  dimension: count_users_completed_assignments {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_users_completed_assignments ;;
    description: "The total number of unique users who completed any type of assignment on the reporting date."
  }

dimension: count_journey_completions {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_journey_completions ;;
    description: "The total number of learning journeys marked as complete on the reporting date."
  }

  dimension: count_learning_program_completions {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_learning_program_completions ;;
    description: "The total number of learning programs marked as complete on the reporting date."
  }

  dimension: count_goal_completions {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_goal_completions ;;
    description: "The total number of goals marked as complete on the reporting date."
  }

  dimension: count_review_completions {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_review_completions ;;
    description: "The total number of performance reviews completed on the reporting date."
  }

  dimension: count_survey_completions {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_survey_completions ;;
    description: "The total number of surveys marked as complete on the reporting date."
  }

  dimension: count_assignments_completed {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_assignments_completed ;;
    description: "The total number of assignments of any type marked as complete on the reporting date."
  }

  dimension: count_assignees_career_assignments {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_assignees_career_assignments ;;
    description: "The number of unique assignees who received career assignments for the organization"
  }

  dimension: count_assignees_goal_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_assignees_goal_assignments ;;
    description: "The number of unique assignees who received goal assignments for the organization"
  }

  dimension: count_assignees_journey_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_assignees_journey_assignments ;;
    description: "The number of unique assignees who received journey assignments for the organization"
  }

  dimension: count_assignees_survey_assignments {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_assignees_survey_assignments ;;
    description: "The number of unique assignees who received survey assignments for the organization"
  }

  dimension: count_assignees_review_assignments {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_assignees_review_assignments ;;
    description: "The number of unique assignees who received review assignments for the organization"
  }

  dimension: count_assignees_assignments {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_assignees_assignments ;;
    description: "The total number of unique assignees who received any type of assignment for the organization"
  }

  dimension: count_assignees_learning_program_assignments {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_assignees_learning_program_assignments ;;
    description: "The number of unique assignees who received learning program assignments for the organization"
  }

  dimension: count_active_users_engage {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_active_users_engage ;;
    description: "The number of distinct users who performed any Engage-related action for the organization on the given date"
  }

  dimension: count_active_users_career {
    group_label: "Careers"
    type: number
    sql: ${TABLE}.count_active_users_career ;;
    description: "The number of distinct users who performed any Career-related action on the given date, including AI-assisted and manual activity and career assignments"
  }

  dimension: count_active_users_learning {
    group_label: "Learning"
    type: number
    sql: ${TABLE}.count_active_users_learning ;;
    description: "The number of distinct users who performed any Learning-related action on the given date, including journeys and learning program assignments"
  }

  dimension: count_active_users_performance {
    group_label: "Performance"
    type: number
    sql: ${TABLE}.count_active_users_performance ;;
    description: "The number of distinct users who performed any Performance-related action on the given date, including goal management, feedback, and review assignments"
  }

  dimension: count_active_users_surveys {
    group_label: "Surveys"
    type: number
    sql: ${TABLE}.count_active_users_surveys ;;
    description: "The number of distinct users who performed any Survey-related action on the given date, including creation, submission and related assignments"
  }

  dimension: count_assigned_tags {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.count_assigned_tags ;;
    description: "The total number of tags assignment within Deel Engage"
  }

  dimension: total_active_worker_users_count {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.total_active_worker_users_count ;;
    description: "The total number of active workers within Deel Engage"
  }

  dimension: pricing_plan_fee {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.pricing_plan_fee ;;
    description: "The pricing for Deel Engage in dollars"
  }

  dimension: minimum_seats {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.minimum_seats ;;
    description: "The minimum seats agreed by the organisation for the Deel Engage contract"
  }

  dimension: invoiced_users {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.invoiced_users ;;
    description: "The number of users that the organisation will be billed for in the invoice month"
  }

  dimension_group: invoice_month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.invoice_month ;;
    description: "The invoice month on a given date"
  }

  dimension: had_deel_engage_temporary_activation {
    group_label: "Core Metrics"
    type: yesno
    sql: ${TABLE}.had_deel_engage_temporary_activation ;;
    description: "Flag indicating if Org had any module temporarily activated during the day"
  }

 ###### ###### ###### ######
###### MEASURES ######
 ###### ###### ###### ######

  measure: count_organization_id {
    group_label: "Core Metrics"
    group_item_label: "Count of distinct organization id"
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization identifier"
  }

  measure: pricing_fee {
    group_label: "Core Metrics"
    type: number
    sql: ${TABLE}.pricing_plan_fee ;;
    description: "The pricing for Deel Engage in dollars"
  }

#}

}

include: "../base/metrics_engage__bu_product_org_daily.view.lkml"

view: +metrics_engage__bu_product_org_daily {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:11/06/24;;
## Updated date:11/06/24;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{



#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_career_assignments {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_career_assignments ;;
    description: "The number of career assignments associated with the organization"
  }

  measure: sum_career_paths {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_career_paths ;;
    description: "The number of career paths defined for the organization"
  }

  measure: sum_ai_created_career_paths {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_ai_created_career_paths ;;
    description: "The number of AI-created career paths for the organization"
  }

  measure: sum_career_frameworks {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_career_frameworks ;;
    description: "The number of career frameworks available for the organization"
  }

  measure: sum_career_competencies {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_career_competencies ;;
    description: "The number of competencies defined for the career framework in the organization"
  }

  measure: sum_career_career_level_resources{
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_career_career_level_resources ;;
    description: "The number of competencies defined for the career framework in the organization"
  }

  measure: sum_learning_journeys {
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_learning_journeys ;;
    description: "The sum of learning journeys associated with the organization"
  }

  measure: sum_learning_journeys_ai_generated {
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_learning_journeys_ai_generated ;;
    description: "The sum of learning journeys associated with the organization"
  }

  measure: sum_performance_feedback_cycle_reports {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_feedback_cycle_reports ;;
    description: "The sum of feedback cycle reports associated with the organization"
  }

  measure: sum_performance_feedback_cycles {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_feedback_cycles ;;
    description: "The sum of performance feedback cycles associated with the organization"
  }

  measure: sum_performance_goals{
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_goals ;;
    description: "The number of performance goals defined in the organization"
  }

  measure: sum_performance_goal_reports{
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_goal_reports ;;
    description: "The number of performance goal reports defined in the organization"
  }

  measure: sum_surveys {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_surveys ;;
    description: "Sum of number of surveys created by the organization"
  }

  measure: sum_surveys_with_descriptions {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_surveys_with_descriptions ;;
    description: "Sum of number of surveys with a description created by the organization"
  }

  measure: sum_surveys_with_attachments {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_surveys_with_attachments ;;
    description: "Sum of number of surveys with a file or url attachment created by the organization"
  }

  measure: sum_survey_submissions {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_survey_submissions ;;
    description: "Sum of number of survey submissions created by an organization"
  }


  measure: count_active_worker_users_count {
    group_label: "Core Metrics"
    label: "Workers"
    type: sum_distinct
    sql: ${TABLE}.total_active_worker_users_count ;;
    description: "The total number of active workers within Deel Engage"
  }

  measure: count_learning_status {
    group_label: "Core Metrics"
    label: "Learning Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.engage_learning_status = 'activated' THEN ${TABLE}.organization_id ELSE NULL END ;;
    description: "The total number of Deel Engage Learning enabled organizations"
  }

  measure: count_performance_orgs {
    group_label: "Core Metrics"
    label: "Performance Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.engage_performance_status = 'activated' THEN ${TABLE}.organization_id ELSE NULL END ;;
    description: "The total number of Deel Engage Performance enabled organizations"
  }

  measure: count_career_orgs {
    group_label: "Core Metrics"
    label: "Career Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.engage_career_status = 'activated' THEN ${TABLE}.organization_id ELSE NULL END ;;
    description: "The total number of Deel Engage Career enabled organizations"
  }

  measure: count_survey_orgs {
    group_label: "Core Metrics"
    label: "Survey Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.engage_survey_status = 'activated' THEN ${TABLE}.organization_id ELSE NULL END ;;
    description: "The total number of Deel Engage Survey enabled organizations"
  }

  measure: count_engage_enabled_organizations{
    group_label: "Core Metrics"
    label: "Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.is_deel_engage_enabled = TRUE then ${TABLE}.organization_id ELSE NULL END ;;
    description: "The count of deel engage enabled organizations"
  }

  measure: count_order_form_total_seats {
    group_label: "Core Metrics"
    group_item_label: "Count of Order Form Seats"
    type: sum_distinct
    sql: ${TABLE}.total_seats ;;
    description: "The current of seats purchased on the Engage order form by an organization"
  }

  measure: sum_career_assignments {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_career_assignments ;;
    description: "The number of career assignments associated with the organization"
  }


  measure: sum_total_assignments {
    group_label: "Core Metrics"
    type: sum
    sql: ${TABLE}.count_total_assignments ;;
    description: "The total number of assignments associated with the organization"
  }

  measure: sum_goal_assignments {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_goal_assignments ;;
    description: "The number of goal assignments associated with the organization"
  }

  measure: sum_journey_assignments {
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_journey_assignments ;;
    description: "The number of journey assignments associated with the organization"
  }

  measure: sum_survey_assignments {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_survey_assignments ;;
    description: "The number of survey assignments associated with the organization"
  }

  measure: sum_review_assignments {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_review_assignments ;;
    description: "The number of review assignments associated with the organization"
  }

  measure: sum_ai_created_competencies {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_ai_created_career_competencies ;;
    description: "The number of AI-created career competencies for the organization"
  }

  measure: sum_ai_created_development_plans {
    group_label: "Career"
    type: sum
    sql: ${TABLE}.count_ai_created_career_development_plan ;;
    description: "The number of AI-created development plans for the organization"
  }



}

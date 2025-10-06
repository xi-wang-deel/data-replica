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
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_career_assignments ;;
    description: "The number of career assignments associated with the organization. Use with the reporting date"
  }

  measure: sum_career_paths {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_career_paths ;;
    description: "The number of career paths defined for the organization. Use with the reporting date"
  }

  measure: sum_ai_created_career_paths {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_ai_created_career_paths ;;
    description: "The number of AI-created career paths for the organization. Use with the reporting date"
  }

  measure: sum_career_frameworks {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_career_frameworks ;;
    description: "The number of career frameworks available for the organization. Use with the reporting date"
  }

  measure: sum_career_competencies {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_career_competencies ;;
    description: "The number of competencies defined for the career framework in the organization. Use with the reporting date"
  }

  measure: sum_career_career_level_resources{
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_career_career_level_resources ;;
    description: "The number of competencies defined for the career framework in the organization. Use with the reporting date"
  }

  measure: sum_learning_journeys {
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_learning_journeys ;;
    description: "The sum of learning journeys associated with the organization. Use with the reporting date"
  }

  measure: sum_learning_journeys_ai_generated {
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_learning_journeys_ai_generated ;;
    description: "The sum of learning journeys associated with the organization. Use with the reporting date"
  }

  measure: sum_performance_feedback_cycle_reports {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_feedback_cycle_reports ;;
    description: "The sum of feedback cycle reports associated with the organization. Use with the reporting date"
  }

  measure: sum_performance_feedback_cycles {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_feedback_cycles ;;
    description: "The sum of performance feedback cycles associated with the organization. Use with the reporting date"
  }

  measure: sum_performance_goals{
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_goals ;;
    description: "The number of performance goals defined in the organization. Use with the reporting date"
  }

  measure: sum_performance_goal_reports{
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_performance_goal_reports ;;
    description: "The number of performance goal reports defined in the organization. Use with the reporting date"
  }

  measure: sum_surveys {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_surveys ;;
    description: "Sum of number of surveys created by the organization. Use with the reporting date"
  }

  measure: sum_surveys_with_descriptions {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_surveys_with_descriptions ;;
    description: "Sum of number of surveys with a description created by the organization. Use with the reporting date"
  }

  measure: sum_surveys_with_attachments {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_surveys_with_attachments ;;
    description: "Sum of number of surveys with a file or url attachment created by the organization. Use with the reporting date"
  }

  measure: sum_survey_submissions {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_survey_submissions ;;
    description: "Sum of number of survey submissions created by an organization. Use with the reporting date"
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
    description: "The total number of Deel Engage Performance enabled organizations. Use with the reporting date"
  }

  measure: count_career_orgs {
    group_label: "Core Metrics"
    label: "Career Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.engage_career_status = 'activated' THEN ${TABLE}.organization_id ELSE NULL END ;;
    description: "The total number of Deel Engage Career enabled organizations. Use with the reporting date"
  }

  measure: count_survey_orgs {
    group_label: "Core Metrics"
    label: "Survey Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.engage_survey_status = 'activated' THEN ${TABLE}.organization_id ELSE NULL END ;;
    description: "The total number of Deel Engage Survey enabled organizations. Use with the reporting date"
  }

  measure: count_engage_enabled_organizations{
    group_label: "Core Metrics"
    label: "Enabled Organizations"
    type: count_distinct
    sql: CASE WHEN ${TABLE}.is_deel_engage_enabled = TRUE then ${TABLE}.organization_id ELSE NULL END ;;
    description: "The count of deel engage enabled organizations. Use with the reporting date"
  }

  measure: count_order_form_total_seats {
    group_label: "Core Metrics"
    group_item_label: "Count of Order Form Seats"
    type: sum_distinct
    sql: ${TABLE}.total_seats ;;
    description: "The current of seats purchased on the Engage order form by an organization. Use with the reporting date"
  }

  measure: sum_career_assignments {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_career_assignments ;;
    description: "The number of career assignments associated with the organization. Use with the reporting date"
  }


  measure: sum_total_assignments {
    group_label: "Core Metrics"
    type: sum
    sql: ${TABLE}.count_total_assignments ;;
    description: "The total number of assignments associated with the organizatio. Use with the reporting date"
  }

  measure: sum_goal_assignments {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_goal_assignments ;;
    description: "The number of goal assignments associated with the organization. Use with the reporting date"
  }

  measure: sum_journey_assignments {
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_journey_assignments ;;
    description: "The number of journey assignments associated with the organization. Use with the reporting date"
  }

  measure: sum_survey_assignments {
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_survey_assignments ;;
    description: "The number of survey assignments associated with the organization. Use with the reporting date"
  }

  measure: sum_review_assignments {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_review_assignments ;;
    description: "The number of review assignments associated with the organization. Use with the reporting date"
  }

  measure: sum_ai_created_competencies {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_ai_created_career_competencies ;;
    description: "The number of AI-created career competencies for the organization. Use with the reporting date"
  }

  measure: sum_ai_created_development_plans {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_ai_created_career_development_plan ;;
    description: "The number of AI-created development plans for the organization. Use with the reporting date"
  }

  measure: users_dates_created_career_paths {
    label: "# Users x Dates - Created Career Paths"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_users_created_career_paths ;;
    description: "The number of users who created career paths for the organization. Use with the reporting date. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_requested_ai_created_career_paths {
    label: "# Users x Dates - Requested Ai Created Career Paths"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_users_requested_ai_created_career_paths ;;
    description: "The number of users who requested AI-created career paths for the organization. Use with the reporting date. If used across multiple dates the same user can be counted multiple times"
  }

  measure: sum_ai_created_career_competencies {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_ai_created_career_competencies ;;
    description: "The number of AI-created career competencies for the organization. Use with the reporting date"
  }

  measure: users_dates_created_career_frameworks {
    label: "# Users x Dates - Created Career Frameworks"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_users_created_career_frameworks ;;
    description: "The number of users who created career frameworks available for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_career_competencies {
    label: "# Users x Dates - Created Career Competencies"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_users_created_career_competencies ;;
    description: "The number of users who created career competencies. If used across multiple dates the same user can be counted multiple times"
  }

  measure: sum_career_development_plans {
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_career_development_plans ;;
    description: "The number of career development plans for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_assigned_career_development_plans {
    label: "# Users x Dates - Assigned Career Development Plans"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_users_assigned_career_development_plans ;;
    description: "The number of users who created career development plans.If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_learning_journeys {
    label: "# Users x Dates - Created Learning Journeys"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_users_created_learning_journeys ;;
    description: "The number of users who created journeys for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_requested_ai_created_learning_journeys {
    label: "# Users x Dates - Requested Ai Created Learning Journeys"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_users_requested_ai_created_learning_journeys ;;
    description: "The number of users who requested AI-created journeys for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_goals {
    label: "# Users x Dates - Created Goals"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_created_goals ;;
    description: "The number of users who created goals for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_linked_urls_added_goals {
    label: "# Users x Dates - Linked Urls Added Goals"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_linked_urls_added_goals ;;
    description: "The number of users who linked URLs to goals for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_comment_added_goals {
    label: "# Users x Dates - Comment Added Goals"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_comment_added_goals ;;
    description: "The number of users who added or updated comments to goals for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_goal_cycles {
    label: "# Users x Dates - Created Goal Cycles"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_created_goal_cycles ;;
    description: "The number of users who created goal cycles for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_surveys {
    label: "# Users x Dates - Created Surveys"
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_users_created_surveys ;;
    description: "The number of users who created surveys for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_survey_submissions {
    label: "# Users x Dates - Survey Submissions"
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_users_survey_submissions ;;
    description: "The number of users who created surveys submissions for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_approved_feedback {
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_approved_feedback ;;
    description: "The distinct count of users who approved any feedback on the given day for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_reviewer_approved_feedback {
    label: "# Users x Dates - Reviewer Approved Feedback"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_reviewer_approved_feedback ;;
    description: "The distinct count of assigned reviewers who approved feedback on the given day for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_reviewer_rejected_feedback {
    label: "# Users x Dates - Reviewer Rejected Feedback"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_reviewer_rejected_feedback ;;
    description: "The distinct count of assigned reviewers who rejected feedback on the given day for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_shared_feedback {
    label: "# Users x Dates - Shared Feedback"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_shared_feedback ;;
    description: "The distinct count of users who shared feedback on the given day for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_peer_nominated_feedback {
    label: "# Users x Dates - Peer Nominated Feedback"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_peer_nominated_feedback ;;
    description: "The distinct count of users who nominated a peer by creating feedback on the given day for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_submitted_feedback {
    label: "# Users x Dates - Submitted Feedback"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_submitted_feedback ;;
    description: "The distinct count of users who submitted feedback they were assigned to complete on the given day for the organization. If used across multiple dates the same user can be counted multiple times"
  }


  measure: users_dates_created_career_assignments {
    label: "# Users x Dates - Career Assignments"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_users_created_career_assignments ;;
    description: "The count of users who created career assignments on the given day for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_goal_assignments {
    label: "# Users x Dates - Goal Assignments"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_created_goal_assignments ;;
    description: "The count of users who created goal assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_journey_assignments {
    label: "# Users x Dates - Journey Assignments"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_users_created_journey_assignments ;;
    description: "The count of users who created learning journey assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_survey_assignments {
    label: "# Users x Dates - Survey Assignments"
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_users_created_survey_assignments ;;
    description: "The count of users who created survey assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_review_assignments {
    label: "# Users x Dates - Review Assignments"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_users_created_review_assignments ;;
    description: "The count of users who created review assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_learning_program_assignments {
    label: "# Users x Dates - Learning Program Assignments"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_users_created_learning_program_assignments ;;
    description: "The total number of unique users who created any type of assignment for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: users_dates_created_assignments {
    label: "# Users x Dates - Created Assignments"
    group_label: "Core Metrics"
    type: sum
    sql: ${TABLE}.count_users_created_assignments ;;
    description: "The total number of unique users who created any type of assignment for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: assignees_users_dates_career_assignments {
    label: "# Assignees Users x Dates - Career Assignments"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_assignees_career_assignments ;;
    description: "The number of unique assignees who received career assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: assignee_users_dates_goal_assignments {
    label: "# Assignees Users x Dates - Goal Assignments"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_assignees_goal_assignments ;;
    description: "The number of unique assignees who received goal assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: assignee_users_dates_journey_assignments {
    label: "# Assignees Users x Dates - Journey Assignments"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_assignees_journey_assignments ;;
    description: "The number of unique assignees who received journey assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: assignee_users_dates_survey_assignments {
    label: "# Assignees Users x Dates - Survey Assignments"
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_assignees_survey_assignments ;;
    description: "The number of unique assignees who received survey assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: assignee_users_dates_review_assignments {
    label: "# Assignees Users x Dates - Review Assignments"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_assignees_review_assignments ;;
    description: "The number of unique assignees who received review assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: assignee_users_dates_assignments {
    label: "# Assignees Users x Dates - Assignments"
    group_label: "Core Metrics"
    type: sum
    sql: ${TABLE}.count_assignees_assignments ;;
    description: "The total number of unique assignees who received any type of assignment for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: assignees_dates_learning_program_assignments {
    label: "# Assignees Users x Dates - Learning Program Assignments"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_assignees_learning_program_assignments ;;
    description: "The number of unique assignees who received learning program assignments for the organization. If used across multiple dates the same user can be counted multiple times"
  }

  measure: active_users_dates_engage {
    label: "# Active Users x Dates - Engage"
    group_label: "Core Metrics"
    type: sum
    sql: ${TABLE}.count_active_users_engage ;;
    description: "The number of distinct users who performed any Engage-related action for the organization on the given date. If used across multiple dates the same user can be counted multiple times"
  }

  measure: active_user_dates_career {
    label: "# Active Users x Dates - Career"
    group_label: "Careers"
    type: sum
    sql: ${TABLE}.count_active_users_career ;;
    description: "The number of distinct users who performed any Career-related action on the given date, including AI-assisted and manual activity and career assignments. If used across multiple dates the same user can be counted multiple times"
  }

  measure: active_user_dates_learning {
    label: "# Active Users x Dates - Learning"
    group_label: "Learning"
    type: sum
    sql: ${TABLE}.count_active_users_learning ;;
    description: "The number of distinct users who performed any Learning-related action on the given date, including journeys and learning program assignments. If used across multiple dates the same user can be counted multiple times"
  }

  measure: active_user_dates_performance {
    label: "# Active Users x Dates - Performance"
    group_label: "Performance"
    type: sum
    sql: ${TABLE}.count_active_users_performance ;;
    description: "The number of distinct users who performed any Performance-related action on the given date, including goal management, feedback, and review assignments. If used across multiple dates the same user can be counted multiple times"
  }

  measure: active_user_dates_surveys {
    label: "# Active Users x Dates - Surveys"
    group_label: "Surveys"
    type: sum
    sql: ${TABLE}.count_active_users_surveys ;;
    description: "The number of distinct users who performed any Survey-related action on the given date, including creation, submission and related assignments. If used across multiple dates the same user can be counted multiple times"
  }

  measure: count_monthly_activated_workers {
    label: "# Workers x Monthly"
    group_label: "Core Metrics"
    type: sum
    sql: case when day(${TABLE}.reporting_date) = 1 then ${TABLE}.total_active_worker_users_count else 0 end;;
    description: "The monthly sum of activated workers in Deel Engage - to be used with the reporting date"
  }

}

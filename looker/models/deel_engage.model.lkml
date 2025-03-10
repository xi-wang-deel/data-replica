connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/deel_engage/*/*.view.lkml"
include: "/looker/views/deel_engage/*/*/*.view.lkml"


# Specific other schemas includes, order alphabetically

include: "../views/core/*/*dim_organization.view.lkml"
include: "../views/core/*/*metrics_engage__bu_product_org_daily.view.lkml"


################
#---EXPLORES---#
################

explore: dim_deel_engage_companies {
  view_label: "Companies"
  label: "Deel Engage"

  join: company_users {
    view_label: "Workers (Company Users)"
    from: dim_deel_engage_company_users
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} = ${company_users.company_id} ;;
  }

  join: assignments{
    view_label: "Assignments"
    from: fact_deel_engage_assignments
    type: left_outer
    relationship: one_to_many
    sql_on: ${company_users.company_user_id} = ${assignments.company_user_id} ;;
  }

  join: deel_engage_activity {
    view_label: "Engage Activity"
    from: metrics_engage__bu_product_org_daily
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.deel_organization_id} = ${deel_engage_activity.organization_id} ;;
  }

  join: career_frameworks {
    view_label: "Career Frameworks"
    from: dim_deel_engage_career_framework
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} =  ${career_frameworks.company_id};;
  }

  join: career_frameworks_assignments {
    view_label: "Career Frameworks Assignments"
    from: dim_deel_engage_career_framework
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} =  ${career_frameworks.role_card_id};;
  }

  join: career_level {
    view_label: "Career Leveling"
    from: dim_deel_engage_career_leveling_framework
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} =  ${career_level.company_id};;
  }

  join: career_leveling_assignments {
    view_label: "Career Leveling Assignments"
    from: dim_deel_engage_career_leveling_framework
    type: left_outer
    relationship: many_to_one
    sql_on: ${assignments.supplementary_assignment_id} =  ${career_leveling_assignments.role_card_level_id} AND ${assignments.assignment_type} = 'career' ;;
  }

  join: competencies {
    view_label: "Career Competency"
    from: dim_deel_engage_career_competencies
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} = ${competencies.company_id};;
  }

  join: competency_assignments{
    view_label: "Career Competency Assignments"
    from: dim_deel_engage_career_competencies
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} = ${competency_assignments.role_card_id};;
  }

  join: career_ai_generation {
    view_label: "Career AI Generation"
    from: dim_deel_engage_ai_generation_request_generations
    type: left_outer
    relationship: one_to_many
    sql_on: ${career_frameworks.role_card_id} =  ${career_ai_generation.generation_id};;
  }


  join: journeys {
    view_label: "Learning Journeys"
    from: dim_deel_engage_journey_structure
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} =  ${journeys.company_id};;
  }

  join: journeys_assignments {
    view_label: "Learning Global Journeys"
    from: dim_deel_engage_journey_structure
    type: left_outer
    relationship: many_to_one
    sql_on: ${assignments.assignment_id} = ${journeys_assignments.journey_id};;
  }

  join: journey_repetitions {
    view_label: "Learning Journey Repetitions"
    from: dim_deel_engage_journey_repetitions
    type: left_outer
    relationship: one_to_many
    sql_on: ${journeys.journey_id} =  ${journey_repetitions.journey_id};;
  }

  join: journey_ai_generation {
    view_label: "Learning AI Generation"
    from: dim_deel_engage_ai_generation_request_generations
    type: left_outer
    relationship: many_to_many
    sql_on: ${journeys.journey_id} =  ${journey_ai_generation.generation_id};;
  }

  join: completions {
    view_label: "Learning Completions"
    from: dim_deel_engage_completions
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} = ${completions.assignment_id};;
}

  join: completions_global_assignments {
    view_label: "Learning Global Completions"
    from: dim_deel_engage_completions
    type: left_outer
    relationship: one_to_many
    sql_on: ${journeys_assignments.journey_id} = ${completions_global_assignments.completable_id};;
  }

  join: learning_automations {
    view_label: "Learning Automations"
    from: dim_deel_engage_assignment_automations
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} = ${learning_automations.assignment_automatable_id};;
  }

  join: surveys {
    view_label: "Surveys"
    from: dim_deel_engage_surveys
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.organization_id} = ${surveys.organization_id}
    AND ${assignments.assignment_type} = 'survey';;
  }

  join: survey_submissions {
    view_label: "Survey Submissions"
    from: dim_deel_engage_survey_submissions
    type: left_outer
    relationship: many_to_one
    sql_on: ${assignments.assignment_id} = ${survey_submissions.assignment_id};;
  }

  join: survey_settings {
    view_label: "Survey Settings"
    from: dim_deel_engage_survey_settings
    type: left_outer
    relationship: one_to_many
    sql_on: ${surveys.survey_id} = ${survey_settings.survey_id};;
  }

  join: zavvy_assignments {
    view_label: "Zavvy Assignments"
    from: dim_deel_engage_assignments
    type: left_outer
    relationship: many_to_one
    sql_on: ${zavvy_assignments.company_user_id} = ${company_users.company_user_id};;
  }

  join: form_submission_scopes {
    view_label: "Survey Form Submission Scopes"
    from: dim_deel_engage_form_submission_scopes
    type: inner
    relationship: one_to_many
    sql_on: ${zavvy_assignments.assignment_id} = ${form_submission_scopes.scopeable_id};;
  }

  join: form_submissions {
    view_label: "Survey Form Submissions"
    from: dim_deel_engage_form_submissions
    type: inner
    relationship: many_to_one
    sql_on: ${form_submission_scopes.form_submission_id} = ${form_submissions.form_submissions_id};;
  }

  join: answers {
    view_label: "Survey Answers"
    from: dim_deel_engage_answers
    type: inner
    relationship: many_to_many
    sql_on: ${form_submission_scopes.form_submission_id} = ${answers.form_submission_id};;
  }

  join: questions {
    view_label: "Survey Questions"
    from: dim_deel_engage_questions
    type: inner
    relationship: many_to_one
    sql_on: ${answers.question_id} = ${questions.question_id};;
  }

  join: answer_option_answers {
    view_label: "Survey Answer Options Answer"
    from: dim_deel_engage_answer_option_answers
    type: left_outer
    relationship: one_to_many
    sql_on: ${answers.answer_id} = ${answer_option_answers.answer_id};;
  }

  join: answer_options {
    view_label: "Survey Answer Options"
    from: dim_deel_engage_answer_options
    type: left_outer
    relationship: many_to_one
    sql_on: ${answer_option_answers.answer_option_id} = ${answer_options.answer_options_id};;
  }

  join: form_submissions_users {
    view_label: "Survey Form Submissions Users"
    from: dim_deel_engage_form_submissions
    type: left_outer
    relationship: one_to_many
    sql_on: ${company_users.company_user_id} = ${form_submissions.company_user_id};;
  }

  join: attachments {
    view_label: "Survey Attachments"
    from: dim_deel_engage_attachments
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.company_user_id} = ${attachments.created_by_hris_organization_user_id}
            AND ${attachments.attachable_type} = 'survey' ;;
  }

  join: feedback_cycles {
    view_label: "Performance Review Cyles"
    from: dim_deel_engage_feedback_cycle_task_hierarchy
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} = ${feedback_cycles.company_id} ;;
  }

  join: feedback_cyles_assignments {
    view_label: "Performance Review Cyles Assignments"
    from: dim_deel_engage_feedback_cycle_task_hierarchy
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} = ${feedback_cyles_assignments.feedback_cycle_id} ;;
  }

  join: feedbacks {
    view_label: "Performance Reviews"
    from: dim_deel_engage_feedback_cycle_task_feedbacks
    type: left_outer
    relationship: many_to_many
    sql_on: ${feedback_cycles.feedback_cycle_task_id} = ${feedbacks.feedback_cycle_task_id} ;;
  }

  join: onboarding_funnel {
    view_label: "Onboarding Funnel"
    from: dim_deel_engage_cs_onboarding_organizations
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.deel_organization_id} = ${onboarding_funnel.organization_id};;
  }

  join: goals {
    view_label: "Performance Goals"
    from: dim_deel_engage_goals
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} = ${goals.company_id} ;;
  }

  join: goal_assignments {
    view_label: "Performance Goals Assignments"
    from: dim_deel_engage_goal_reports
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} = ${goal_assignments.goal_report_id} ;;
  }

  join: goal_reports {
    view_label: "Performance Goals Reports"
    from: dim_deel_engage_goal_reports
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.company_id} = ${goal_reports.company_id} ;;
  }

  join: goal_report_assignments {
    view_label: "Performance Goals Reports Assignments"
    from: dim_deel_engage_goal_reports
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.company_id} = ${goal_report_assignments.company_id} ;;
  }

  join: goal_status {
    view_label: "Performance Goals Status"
    from: dim_deel_engage_goal_statuses
    type: left_outer
    relationship: one_to_many
    sql_on: ${goals.goal_id} = ${goal_status.goal_id} ;;
  }

  join: goal_status_assignments {
    view_label: "Performance Goals Status Assignments"
    from: dim_deel_engage_goal_statuses
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} = ${goal_status_assignments.goal_id} AND ${assignments.assignment_type} = 'goal';;
  }



  join: dim_organization {
    view_label: ">>> Organization Dimensions"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_engage_activity.organization_id} = ${dim_organization.organization_id};;
  }

}

explore: dim_deel_engage_cs_onboarding_organizations {
  label: "Deel Engage Onboarding"
  view_label: "Deel Engage CS Onboarding"

  join: dim_organization {
    view_label: "Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_engage_cs_onboarding_organizations.organization_id} = ${dim_organization.organization_id} ;;
  }
}


explore: dim_deel_engage_ats_jobs {
  label: "Deel Engage ATS"
  view_label: "Jobs"

  join: dim_deel_engage_ats_job_postings {
    view_label: "Job Postings"
    from: dim_deel_engage_ats_job_postings
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_deel_engage_ats_jobs.job_id} = ${dim_deel_engage_ats_job_postings.job_id} ;;
  }

  join: fact_deel_engage_ats_applications {
    view_label: "Applications"
    from: fact_deel_engage_ats_applications
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_deel_engage_ats_applications.job_id} = ${dim_deel_engage_ats_jobs.job_id} ;;
  }

  join: dim_deel_engage_ats_interview_plans {
    view_label: "Interview Plans"
    from: dim_deel_engage_ats_interview_plans
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_engage_ats_jobs.job_id} = ${dim_deel_engage_ats_interview_plans.job_id} ;;
  }

  join: dim_deel_engage_ats_organizations {
    view_label: "ATS Organizations"
    from: dim_deel_engage_ats_organizations
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_deel_engage_ats_jobs.organization_id} = ${dim_deel_engage_ats_organizations.organization_id} ;;
  }

  join: dim_deel_engage_ats_locations {
    view_label: "Locations"
    from: dim_deel_engage_ats_locations
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_deel_engage_ats_locations.organization_id} = ${dim_deel_engage_ats_organizations.organization_id} ;;
  }

  join: dim_organization {
    view_label: "Organzations"
    from: dim_organization
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_deel_engage_ats_jobs.organization_id} = ${dim_organization.organization_uuid} ;;
  }

}

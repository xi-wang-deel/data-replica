connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/deel_engage/*/*.view.lkml"
include: "/looker/views/deel_engage/*/*/*.view.lkml"


# Specific other schemas includes, order alphabetically

include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "../views/core/*/*dim_organization.view.lkml"
include: "../views/core/*/*dim_hris_organization_users.view.lkml"
include: "/looker/views/core/*/*dim_hris_profiles.view.lkml"
include: "../views/deel_engage/*/*metrics_engage__bu_product_org_daily.view.lkml"

include: "/looker/views/success/*/*cs_onboarding.view.lkml"
include: "/looker/views/success/*/*fact_success_organization_monthly.view.lkml"


################
#---EXPLORES---#
################

explore: dim_deel_engage_companies {
  view_label: "Companies"
  label: "Deel Engage"

  fields: [ALL_FIELDS*, -assignments.goal_owner_name]

  join: dim_organization {
    view_label: ">>> Organization Dimensions"
    type: inner
    relationship: one_to_one
    sql_on: ${dim_deel_engage_companies.organization_id} = ${dim_organization.organization_id};;
  }

  join: deel_engage_activity {
    view_label: "Engage Activity"
    from: metrics_engage__bu_product_org_daily
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} = ${deel_engage_activity.organization_id} ;;
  }

  join: company_users {
    view_label: "Workers (Company Users)"
    from: dim_hris_organization_users
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} = ${company_users.organization_id};;
  }

  join: user_activity_daily {
    view_label: "Engage User Daily Activity"
    from: fact_deel_engage_user_activity_daily
    type: left_outer
    relationship: one_to_many
    sql_on: ${company_users.hris_organization_user_id} = ${user_activity_daily.hris_organization_user_id} AND
      ${company_users.organization_id} = ${user_activity_daily.organization_id} AND ${user_activity_daily.organization_id} IS NOT NULL  ;;
  }


  join: assignments {
    view_label: "Assignments"
    from: fact_deel_engage_assignments
    type: left_outer
    relationship: one_to_many
    sql_on: ${company_users.hris_organization_user_id} = ${assignments.hris_organization_user_id}
    AND (${assignments.hris_organization_user_id} = ${completions.completion_by_hris_organization_user_id});;
  }

  join: assignments_goals {
    view_label: "Deel HQ Goals"
    from: fact_deel_engage_assignments
    type: left_outer
    relationship: one_to_many
    sql_on: ${goals.goal_id} = ${assignments_goals.assignable_id} AND ${assignments_goals.assignment_type} = 'goal' ;;
    fields: [assignments_goals.goal_owner_name]
  }

  join: career_frameworks {
    view_label: "Career Frameworks"
    from: dim_deel_engage_career_framework
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} =  ${career_frameworks.organization_id};;
  }

  join: career_level {
    view_label: "Career Leveling"
    from: dim_deel_engage_career_leveling_framework
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} =  ${career_level.organization_id};;
  }

  join: competencies {
    view_label: "Career Competency"
    from: dim_deel_engage_career_competencies
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} = ${competencies.organization_id};;
  }

  join: ai_creation {
    view_label: "AI Creation"
    from: dim_deel_engage_ai_creation
    type: left_outer
    relationship: one_to_one
    sql_on: ${company_users.hris_organization_user_id} =  ${ai_creation.requested_by_hris_organization_user_id};;
  }

  join: journeys {
    view_label: "Learning Journeys"
    from: dim_deel_engage_journey_structure
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} =  ${journeys.organization_id};;
  }

  join: deel_academy_journeys {
    view_label: "Deel Academy Learning Journeys"
    from: dim_deel_engage_journey_structure
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignable_id} =  ${deel_academy_journeys.journey_id};;
  }

  join: learning_programs{
    view_label: "Learning Programs"
    from: dim_deel_engage_learning_programs
    type: left_outer
    relationship: many_to_many
    sql_on: ${company_users.hris_organization_user_id} = ${learning_programs.created_by_hris_organization_user_id}
          AND ${learning_programs.journey_id} = ${journeys.journey_id}
          AND ${learning_programs.organization_id} = ${dim_deel_engage_companies.organization_id};;
  }

  join: completions {
    view_label: "Completions"
    from: dim_deel_engage_completions
    type: left_outer
    relationship: one_to_many
    sql_on: ${company_users.hris_organization_user_id} = ${completions.completion_by_hris_organization_user_id}
    AND (
    (${completions.completable_id} = ${journeys.journey_id})
    OR (${completions.completable_id} = ${journeys.step_id})
    OR (${completions.completable_id} = ${journeys.task_id})
    OR (${completions.completable_id} = ${learning_programs.learning_program_id})
    )
    ;;
  }

  join: surveys {
    view_label: "Surveys"
    from: dim_deel_engage_surveys
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} = ${surveys.organization_id};;
  }

  join: form_submission_scopes {
    view_label: "Survey Form Submission Scopes"
    from: dim_deel_engage_form_submission_scopes
    type: inner
    relationship: one_to_many
    sql_on: ${assignments.assignment_id} = ${form_submission_scopes.scopeable_id};;
  }

  join: form_submissions {
    view_label: "Survey Form Submissions"
    from: dim_deel_engage_form_submissions
    type: inner
    relationship: many_to_one
    sql_on: ${form_submission_scopes.form_submission_id} = ${form_submissions.form_submission_id};;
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

  join: review_cycles {
    view_label: "Performance Review Cyles"
    from: dim_deel_engage_review_cycle_task_hierarchy
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} = ${review_cycles.organization_id} ;;
  }

  join: reviews {
    view_label: "Performance Reviews"
    from: dim_deel_engage_review_cycle_task_feedbacks
    type: left_outer
    relationship: many_to_many
    sql_on: ${review_cycles.review_cycle_task_id} = ${reviews.review_cycle_task_id} ;;
  }

  join: onboarding_funnel {
    view_label: "Onboarding Funnel"
    from: dim_deel_engage_cs_onboarding_organizations
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} = ${onboarding_funnel.organization_id};;
  }

  join: goals {
    view_label: "Performance Goals"
    from: dim_deel_engage_goals
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_deel_engage_companies.organization_id} = ${goals.organization_id} ;;
  }

  join: goal_status {
    view_label: "Performance Goals Status"
    from: dim_deel_engage_goal_statuses
    type: left_outer
    relationship: one_to_many
    sql_on: ${goals.goal_id} = ${goal_status.goal_id} ;;
  }

  join: health_and_safety_completions {
    view_label: "Health and Safety Completions"
    from: dim_deel_engage_health_and_safety_completions
    type: left_outer
    relationship: one_to_many
    sql_on: ${company_users.hris_organization_user_id} = ${health_and_safety_completions.hris_organization_user_id} ;;
  }

  join: deel_hq_goals {
    view_label: "Deel HQ Goals"
    from: fact_deel_engage_deel_hq_goals
    type: left_outer
    relationship: one_to_one
    sql_on: ${goals.goal_id} = ${deel_hq_goals.goal_id} ;;
  }

  join: deel_hq_milestones {
    view_label: "Deel HQ  Milestones"
    from: dim_deel_engage_goal_cycles_milestones
    type: left_outer
    relationship: one_to_many
    sql_on: ${goals.goal_id} = ${deel_hq_milestones.goal_id} ;;
  }

  join: goal_links{
    view_label: "Performance Goal Links"
    from:  fact_deel_engage_linked_urls
    type:  left_outer
    relationship: one_to_one
    sql_on: ${goals.goal_id} = ${goal_links.url_linkable_id} ;;
  }

  join: hris_profiles {
    view_label: "Deel HR HRIS Profiles"
    from:  dim_hris_profiles
    type:  left_outer
    relationship: one_to_one
    sql_on: ${company_users.hris_profile_id} = ${hris_profiles.hris_profile_id} ;;
  }

  join: deel_hq_profiles {
    view_label: "Deel HQ Goal Profiles"
    from: fact_deel_engage_deel_hq_goals
    type: left_outer
    relationship: one_to_one
    sql_on: ${company_users.hris_organization_user_id} = ${deel_hq_goals.created_by_hris_organization_user_id} ;;
  }

  join: dim_contracts {
    view_label: "Contracts"
    from: dim_contracts
    type: left_outer
    relationship: one_to_one
    sql_on: ${hris_profiles.hris_profile_id} =  ${dim_contracts.hris_profile_id} ;;
  }

  join: dim_organization_deel_academy {
    from: dim_organization
    view_label: "Organization Dimensions (for Deel Academy use-cases)"
    type: left_outer
    relationship: one_to_one
    sql_on: ${completions.user_organization_id} = ${dim_organization_deel_academy.organization_id};;
  }

  join: career_development_plans {
    view_label: "Career Development Plans"
    from: dim_deel_engage_career_development_plans
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${career_development_plans.organization_id} ;;
  }

  join: fact_success_organization_monthly {
    view_label: "Fact Success Organization Monthly"
    type: left_outer
    relationship: many_to_one
    sql_on:
      ${completions.user_organization_id} = ${fact_success_organization_monthly.organization_id}
      and ${fact_success_organization_monthly.reporting_month} = to_char(date_trunc('month', dateadd(month, -1, current_date)), 'YYYY-MM')
    ;;
  }

  join: cs_onboarding {
    view_label: "CS Onboarding"
    type: left_outer
    relationship: many_to_many
    sql_on:
      ${completions.user_organization_id} = ${cs_onboarding.organization_id}
    ;;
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

  join: candidate_emails {
    view_label: "Candidate Emails"
    from: dim_deel_engage_ats_candidate_emails
    type: left_outer
    relationship: many_to_many
    sql_on: ${fact_deel_engage_ats_applications.application_id} = ${candidate_emails.application_id} ;;
  }

}

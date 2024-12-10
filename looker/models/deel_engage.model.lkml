connection: "snowflake_analytics"

# Source schema includes

include: "../views/dbt_deel_engage/*/*.view.lkml"
include: "../views/dbt_core/*/*.view.lkml"
# Specific other schemas includes, order alphabetically

include: "../views/dbt_postgres_rds/dim_organization.view.lkml"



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
    sql_on: ${assignments.assignment_id} =  ${career_frameworks.role_card_id};;
  }

  join: career_leveling {
    view_label: "Career Leveling"
    from: dim_deel_engage_career_leveling_framework
    type: left_outer
    relationship: many_to_one
    sql_on: ${assignments.supplementary_assignment_id} =  ${career_leveling.role_card_level_id} AND ${assignments.assignment_type} = 'career' ;;
  }

  join: competencies {
    view_label: "Career Competencies"
    from: dim_deel_engage_career_competencies
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.assignment_id} = ${competencies.role_card_id};;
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
    view_label: "Learnng Automations"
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

  join: attachments {
    view_label: "Survey Attachments"
    from: dim_deel_engage_attachments
    type: left_outer
    relationship: many_to_many
    sql_on: ${assignments.company_user_id} = ${attachments.created_by_hris_organization_user_id}
            AND ${attachments.attachable_type} = 'survey' ;;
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

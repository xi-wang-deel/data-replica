view: application_survey_submissions {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_integrations.application_survey_submissions
    -- if prod -- analytics.dbt_deel_integrations.application_survey_submissions
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'BOHDAN_KARASOV' ;;
## Created date:10/18/23;;
## Updated date:10/18/23;;
## Description:'Data Owner: Matt Chequers, Connectivity & Fintech\n\nSlack Channel ID: C05BE04PLTF\n\nDEV Owner: Connectivity - API\n\nThis model is a joined version of survey submissions with survey applications data.\n\nThe grain of this model is 1 row per app submitted.\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      organization_id,
      user_id,
      variant,
      category,
      application_name,
      tier
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: survey_submission_id {
    type: number
    sql: ${TABLE}.survey_submission_id ;;
    description: "Id of the survey submission"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to `deel_public.organizations` table"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "Reference to `deel_public.users` table"
  }

  dimension: submission_application_id {
    type: number
    sql: ${TABLE}.submission_application_id ;;
    description: "Application id as it appears in the submissions table. Reference to `deel_integrations.survey_applications`"
  }

  dimension: variant {
    type: string
    sql: ${TABLE}.variant ;;
    description: "Survey variant identifier"
  }

  dimension: application_name {
    type: string
    sql: ${TABLE}.application_name ;;
    description: "Lower case application name. The non-null application name in survey applications data is preferred over that found in survey submissions data."
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "Category of the application"
  }

  dimension: tier {
    type: number
    sql: ${TABLE}.tier ;;
    description: "Application popularity tier"
  }

  dimension_group: created_at {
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
    description: "When the submission was created"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
    description: "The number of submissions"
  }

  measure: count_organizations {
    hidden: no
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "The number of unique organization IDs"
  }

  measure: count_users {
    hidden: no
    type: count_distinct
    sql: ${user_id} ;;
    drill_fields: [detail*]
    description: "The number of unique user IDs"
  }

  measure: count_applications {
    hidden: no
    type: count_distinct
    sql: ${application_name} ;;
    drill_fields: [detail*]
    description: "The number of unique application names"
  }

#}

}

view: fact_application_survey_submissions {
  sql_table_name:
    -- if dev -- dev_analytics.connectivity.fact_application_survey_submissions
    -- if prod -- analytics.connectivity.fact_application_survey_submissions
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:10/18/23;;
## Updated date:09/24/24;;
## Description:'This model provides application requests submitted on the App Store, with one row per submitted app.';;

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
      application_category,
      application_name,
      application_tier,
      additional_information_submitted
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: survey_submission_id {
    type: number
    sql: ${TABLE}.survey_submission_id ;;
    description: "Id of the survey submission."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "A reference to the organization for the submission."
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "A reference to the user who submitted the review."
  }

  dimension: survey_application_id {
    type: number
    sql: ${TABLE}.survey_application_id ;;
    description: "The ID of the application, can be NULL since users can submit any app as text."
  }

  dimension: variant {
    type: string
    sql: ${TABLE}.variant ;;
    description: "Survey variant identifier"
  }

  dimension: application_name {
    type: string
    sql: ${TABLE}.application_name ;;
    description: "Name of the application."
  }

  dimension: application_category {
    type: string
    sql: ${TABLE}.application_category ;;
    description: "Category of the application"
  }

  dimension: additional_information_submitted {
    type: string
    sql: ${TABLE}.application_category ;;
    description: "Additional information submitted by the user."
  }

  dimension: application_tier {
    type: number
    sql: ${TABLE}.application_tier ;;
    description: "Application popularity tier"
  }

  dimension: is_subscribed_to_email_list {
    type: yesno
    sql: ${TABLE}.is_subscribed_to_email_list ;;
    description: "Indicates if the user subcribed to the apps launch email list."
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
    description: "Timestamp when the submission is created"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_submissions {
    type: count
    drill_fields: [detail*]
    description: "The number of submissions"
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "The number of unique organization IDs"
  }

  measure: count_users {
    type: count_distinct
    sql: ${user_id} ;;
    drill_fields: [detail*]
    description: "The number of unique user IDs"
  }

  measure: count_applications {
    type: count_distinct
    sql: ${application_name} ;;
    drill_fields: [detail*]
    description: "The number of unique application names"
  }

#}

}

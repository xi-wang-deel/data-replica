view: dim_deel_engage_companies {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_companies
   -- if prod -- analytics.engage.dim_deel_engage_companies
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:06/04/24;;
## Updated date:06/04/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "A unique identifier for the company within the Zavvy system"
  }

  dimension: deel_organization_id {
    type: number
    sql: ${TABLE}.deel_organization_id ;;
    description: "A unique identifier for the company within the Deel organization system"
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}.company_name ;;
    description: "The name of the company"
  }

  dimension: preferred_locale {
    type: string
    sql: ${TABLE}.preferred_locale ;;
    description: "The preferred locale for the company"
  }

  dimension: deel_environment_slug {
    type: string
    sql: ${TABLE}.deel_environment_slug ;;
    description: "The slug representing the Deel environment associated with the company"
  }

  dimension: auto_generated_default_tz_name {
    type: string
    sql: ${TABLE}.auto_generated_default_tz_name ;;
    description: "The automatically generated default timezone name for the company"
  }

  dimension: default_timezone_name {
    type: string
    sql: ${TABLE}.default_timezone_name ;;
    description: "The default timezone name for the company"
  }

  dimension_group: created_at {
    group_label: "Timestamps"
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
    description: "The timestamp when the company record was created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The timestamp when the company record was last updated"
  }

  dimension_group: switch_to_company_users_by_company_index_at {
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
    sql: ${TABLE}.switch_to_company_users_by_company_index_at ;;
    description: "The timestamp when the company switched to using company users by company index"
  }

  dimension_group: first_assignment_created {
    group_label: "Timestamps"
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
    sql: ${TABLE}.first_assignment_created_at ;;
    description: "The timestamp when the company first created an assignment"
  }

  dimension: is_paying {
    type: yesno
    sql: ${TABLE}.is_paying ;;
    description: "A boolean flag indicating whether the company is currently paying for services"
  }

  dimension_group: first_career_assignment_at {
    group_label: "Timestamps"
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
    sql: ${TABLE}.first_career_assignment_at ;;
    description: "First career assignment created by the organization"
  }

  dimension_group: first_goal_assignment_at {
    group_label: "Timestamps"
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
    sql: ${TABLE}.first_goal_assignment_at ;;
    description: "First goal assignment timestamp created by the organization"
  }

  dimension_group: first_journey_assignment_at {
    group_label: "Timestamps"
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
    sql: ${TABLE}.first_journey_assignment_at ;;
    description: "First learning assignment timestamp created by the organization"
  }

  dimension_group: first_survey_assignment_at {
    group_label: "Timestamps"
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
    sql: ${TABLE}.first_survey_assignment_at ;;
    description: "First survey assignment timestamp created by the organization"
  }

  dimension_group: fiftieth_assignment_at {
    group_label: "Timestamps"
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
    sql: ${TABLE}.fiftieth_assignment_at ;;
    description: "The fiftieth (50th) assignment timestamp created by the organization"
  }

  dimension_group: tenth_assignment_at {
    group_label: "Timestamps"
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
    sql: ${TABLE}.tenth_assignment_at ;;
    description: "The tenth (10th) assignment timestamp created by the organization"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}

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
    primary_key: yes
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
    group_label: "First Assignment Timestamp"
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
    group_label: "First Career Assignment Timestamp"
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
    group_label: "First Goal Assignment Timestamp"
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
    group_label: "First Journey Assignment Timestamp"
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
    group_label: "First Survey Assignment Timestamp"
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

  dimension_group: first_review_assignment_at {
    group_label: "First Review Assignment Timestamp"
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
    sql: ${TABLE}.first_review_assignment_at ;;
    description: "First review assignment timestamp created by the organization"
  }

  dimension_group: fiftieth_assignment_at {
    group_label: "50th Assignment Timestamp"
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
    group_label: "10th Assignment Timestamp"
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

  dimension_group: engage_enabled {
    group_label: "Engage Enabled Timestamp"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.engage_enabled_date ;;
    description: "The date when the organization was engage enabled during the onboarding process in Gainsight"
  }

  dimension: days_to_first_goal_assignment {
    label: "Days to First Goal Assignment"
    type: number
    sql: ${TABLE}.days_to_first_goal_assignment ;;
    description: "The number of days from engage enabled to the first goal assignment"
  }

  dimension: days_to_first_journey_assignment {
    label: "Days to First Journey Assignment"
    type: number
    sql: ${TABLE}.days_to_first_journ_assignment ;;
    description: "The number of days from engage enabled to the first journey assignment"
  }

  dimension: days_to_first_review_assignment {
    label: "Days to First Review Assignment"
    type: number
    sql: ${TABLE}.days_to_first_review_assignment ;;
    description: "The number of days from engage enabled to the first review assignment"
  }

  dimension: days_to_first_survey_assignment {
    label: "Days to First Survey Assignment"
    type: number
    sql: ${TABLE}.days_to_first_survey_assignment ;;
    description: "The number of days from engage enabled to the first survey assignment"
  }

  dimension: days_to_first_assignment {
    label: "Days to First Assignment"
    type: number
    sql: ${TABLE}.days_to_first_assignment ;;
    description: "The number of days from engage enabled to the first goal assignment"
  }

  dimension: days_1st_to_10th_assignment {
    label: "Days 1 to 10 Assignment"
    type: number
    sql: datediff('day',${TABLE}.first_assignment_created_at ,${TABLE}.tenth_assignment_at) ;;
    description: "The number of days from 1st to 10th Assignment"
  }

  dimension: days_10th_to_50th_assignment {
    label: "Days 10 to 50 Assignment"
    type: number
    sql: datediff('day', ${TABLE}.tenth_assignment_at, ${TABLE}.fiftieth_assignment_at) ;;
    description: "The number of days from 10th to 50th Assignment"
  }

  dimension: days_to_first_career_assignment {
    label: "Days to First Career Assignment"
    type: number
    sql: ${TABLE}.days_to_first_career_assignment ;;
    description: "The number of days from engage enabled to the first career assignment"
  }

  dimension: days_signed_to_start {
    type: number
    sql: ${TABLE}.days_signed_to_start ;;
    description: "The days between the order form signed date and the order form product start date"
  }

  dimension: days_start_to_enabled {
    type: number
    sql: ${TABLE}.days_start_to_enabled ;;
    description: "The days between the order form product start date and the engage enabled date"
  }

  dimension: days_enabled_to_worker {
    type: number
    sql: ${TABLE}.days_enabled_to_worker ;;
    description: "The days between the day the organization was enabled and the first active worker"
  }

  dimension: days_worker_to_assignment {
    type: number
    sql: ${TABLE}.days_worker_to_assignment ;;
    description: "The days between the first worker made active and the first assignment"
  }

  dimension_group: signed_date {
    group_label: "OF Signed At Timestamp"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.signed_date ;;
    description: "The date the Order Form was signed for the Deel Engage product"
  }

  dimension_group: product_start_date {
    group_label: "OF Start Date Timestamp"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.product_start_date ;;
    description: "The date the Deel Engage is set to start based on the Order Form date"
  }

  dimension_group: first_worker_assigned_date {
    group_label: "First Worker Assigned Date"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_worker_assigned_date ;;
    description: "The date the first worker was added to Deel Engage"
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

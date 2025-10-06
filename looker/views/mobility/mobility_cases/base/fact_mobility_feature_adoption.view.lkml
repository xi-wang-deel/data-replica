view: fact_mobility_feature_adoption {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_feature_adoption
   -- if prod -- analytics.mobility.fact_mobility_feature_adoption
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:07/10/25;;
## Updated date:07/10/25;;
## Description:'Table that contains all feature adoption events related to mobility.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "A unique identifier for each record, generated as a surrogate key using the combination of event_name, reporting_date, and process_id."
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
    description: "The date for which the data is reported. This is derived from the created_at field in the source data."
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}.event_name ;;
    description: "The name of the event, derived by concatenating the resource and action fields in lowercase with an underscore."
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "ID of the process"
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "ID of the case"
  }

  dimension: is_active_case_on_date {
    type: yesno
    sql: ${TABLE}.is_active_case_on_date ;;
    description: "Indicates whether the case was active on the reporting date. A value of true means the case was active (either not closed or closed after the reporting date), and false means it was not."
  }

  dimension: event_count {
    type: number
    sql: ${TABLE}.event_count ;;
    description: "Represents the count of distinct activity events for a specific feature (event_name) on a given reporting date, grouped by process ID."
  }

  dimension: adoption_status {
    type: number
    sql: ${TABLE}.adoption_status ;;
    description: "Indicates whether the feature was adopted on the reporting date. A value of 1 means the feature was adopted (event_count >= 1), and 0 means it was not."
  }

  dimension: overall_adoption_status {
    type: number
    sql: ${TABLE}.overall_adoption_status ;;
    description: "Indicates whether the feature was adopted overall. A value of 1 means the feature was adopted (event_count >= 1), and 0 means it was not."
  }

  dimension: first_adoption_date {
    type: date
    sql: ${TABLE}.first_adoption_date ;;
    description: "Identifies the earliest reporting date when a specific feature (event_name) was first adopted (event_count > 0) for a given process ID."
  }

#}

}

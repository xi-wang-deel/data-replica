view: fact_peo_user_events_pivoted {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_peo.fact_peo_user_events_pivoted
   -- if prod -- analytics.dbt_deel_peo.fact_peo_user_events_pivoted
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:06/11/24;;
## Updated date:06/11/24;;
## Description:'Table showing key timestamps (requests + approvals) per PEO contract requesting each resource';;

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

  dimension: unique_key {
    type: number
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for pivoted PEO user events, consisting of contract_id + resource_id."
  }

  dimension: prism_resource_request_id {
    type: number
    sql: ${TABLE}.prism_resource_request_id ;;
    description: "Unique identifier of Prism Resource Request"
  }

  dimension: deel_contract_id {
    type: number
    sql: ${TABLE}.deel_contract_id ;;
    description: "The related contract id in which originated the changes for this event if applicable"
  }

  dimension: deel_profile_id {
    type: number
    sql: ${TABLE}.deel_profile_id ;;
    description: "Deel backend profile id to which this row will be related"
  }

  dimension: resource_id {
    type: string
    sql: ${TABLE}.resource_id ;;
    description: "The resource id related to the event if applicable"
  }

  dimension_group: position_requested_timestamp {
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
    sql: ${TABLE}.position_requested_timestamp ;;
    description: "Timestamp when position was requested"
  }

  dimension_group: position_approved_timestamp {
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
    sql: ${TABLE}.position_approved_timestamp ;;
    description: "Timestamp when position was approved"
  }

  dimension_group: work_location_requested_timestamp {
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
    sql: ${TABLE}.work_location_requested_timestamp ;;
    description: "Timestamp when work location was requested"
  }

  dimension_group: work_location_approved_timestamp {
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
    sql: ${TABLE}.work_location_approved_timestamp ;;
    description: "Timestamp when position was approved"
  }

  dimension_group: ru_started_timestamp {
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
    sql: ${TABLE}.ru_started_timestamp ;;
    description: "Timestamp when RU (Risk Underwriting Questionnaire) was started"
  }

  dimension_group: ru_submitted_timestamp {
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
    sql: ${TABLE}.ru_submitted_timestamp ;;
    description: "Timestamp when RU (Risk Underwriting Questionnaire) was submitted"
  }

  dimension_group: ghq_started_timestamp {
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
    sql: ${TABLE}.ghq_started_timestamp ;;
    description: "Timestamp when GHQ (Group Health Questionnaire) was started"
  }

  dimension_group: ghq_submitted_timestamp {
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
    sql: ${TABLE}.ghq_submitted_timestamp ;;
    description: "Timestamp when GHQ (Group Health Questionnaire) was submitted"
  }

  dimension_group: services_selected_timestamp {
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
    sql: ${TABLE}.services_selected_timestamp ;;
    description: "Timestamp when services were selected"
  }

  dimension_group: entity_created_timestamp {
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
    sql: ${TABLE}.entity_created_timestamp ;;
    description: "Timestamp when entity was created"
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
  }

#}

}

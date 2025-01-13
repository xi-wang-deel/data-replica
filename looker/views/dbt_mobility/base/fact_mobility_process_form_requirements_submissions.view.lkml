view: fact_mobility_process_form_requirements_submissions {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_process_form_requirements_submissions
   -- if prod -- analytics.mobility.fact_mobility_process_form_requirements_submissions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/10/25;;
## Updated date:01/10/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique Id for the record"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension: form_id {
    type: string
    sql: ${TABLE}.form_id ;;
    description: "Unique Id for the record"
  }

  dimension: is_required {
    type: yesno
    sql: ${TABLE}.is_required ;;
    description: "Marks if the requirement is additional or standard"
  }

  dimension: has_form_submission {
    type: yesno
    sql: ${TABLE}.has_form_submission ;;
    description: "Boolean for the requirement having a submission"
  }

  dimension: submission_status {
    type: string
    sql: ${TABLE}.submission_status ;;
    description: "Status of the submission"
  }

  dimension: form_submission_id {
    type: string
    sql: ${TABLE}.form_submission_id ;;
    description: ""
  }

  dimension_group: required_at {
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
    sql: ${TABLE}.required_at ;;
    description: "Timestamp of record requirement"
  }

  dimension_group: submitted_at {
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
    sql: ${TABLE}.submitted_at ;;
    description: "Timestamp of record submission"
  }

#}

}

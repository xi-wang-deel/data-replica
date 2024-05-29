view: deel_mobility_process_document_submissions {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_mobility.deel_mobility_process_document_submissions
   -- if prod -- analytics.dbt_mobility.deel_mobility_process_document_submissions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:05/16/24;;
## Updated date:05/16/24;;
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

  dimension: process_document_submission_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.process_document_submission_id ;;
    description: "Unique ID for the record"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension: author_id {
    type: string
    sql: ${TABLE}.author_id ;;
    description: "Unique ID of the user who submitted the process document"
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
    description: "timestamp for record creation"
  }

  dimension: document_id {
    type: string
    sql: ${TABLE}.document_id ;;
    description: ""
  }

  dimension: document_owner_id {
    type: string
    sql: ${TABLE}.document_owner_id ;;
    description: "ID of the person who submitted the document"
  }

  dimension: document_type_id {
    type: string
    sql: ${TABLE}.document_type_id ;;
    description: "Unique ID for the Record"
  }

  dimension: status {
    sql: ${TABLE}.status ;;
    description: "Status of the Record"
  }

  dimension: rejection_reason_name {
  sql: ${TABLE}.rejection_reason_name ;;
  description: "Reason for the document being rejected"
  }

  dimension_group: document_created_at {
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
    sql: ${TABLE}.document_created_at ;;
    description: "timestamp for document creation"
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

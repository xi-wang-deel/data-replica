view: fact_peo_compliance_document_submissions {
  sql_table_name:
   -- if dev -- dev_analytics.peo.fact_peo_compliance_document_submissions
   -- if prod -- analytics.peo.fact_peo_compliance_document_submissions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:12/19/24;;
## Updated date:12/19/24;;
## Description:'This table contains all the PEO employee compliance documents.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier for the submission of the compliance document for the contract"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform"
  }

  dimension: contract_requirement_id {
    type: number
    sql: ${TABLE}.contract_requirement_id ;;
    description: "foreign key if the submission is related to a contract requirement"
  }

  dimension: peo_file_submission_id {
    type: number
    sql: ${TABLE}.peo_file_submission_id ;;
    description: "Table row identification value"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "title to display"
  }

  dimension: required_type {
    type: string
    sql: ${TABLE}.required_type ;;
    description: "Indicates if it is required or optional and when"
  }

  dimension: is_submitted {
    type: yesno
    sql: ${TABLE}.is_submitted ;;
    description: "Indicates if document has been submitted"
  }

  dimension: is_required_in_30_days {
    type: yesno
    sql: ${TABLE}.is_required_in_30_days ;;
    description: "Indicates if submission is required within 30 days"
  }

  dimension: is_required_immediately {
    type: yesno
    sql: ${TABLE}.is_required_immediately ;;
    description: "Indicates if submission is required immediately"
  }

  dimension: is_optional {
    type: yesno
    sql: ${TABLE}.is_optional ;;
    description: "Indicates if submission is optional"
  }

  dimension_group: submitted_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.submitted_at ;;
    description: "Timestamp indicating when requirement has been submitted"
  }

#}

}

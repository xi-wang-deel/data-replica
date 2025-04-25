view: fact_anon_report_replies {
  sql_table_name:
   -- if dev -- dev_analytics.extras.fact_anon_report_replies
   -- if prod -- analytics.extras.fact_anon_report_replies
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:04/25/25;;
## Updated date:04/25/25;;
## Description:'This table stores all the replies created through Anonymous Reporting';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: anon_report_reply_id {
    type: string
    sql: ${TABLE}.anon_report_reply_id ;;
    description: "Unique identifier of the report reply"
  }

  dimension: anon_report_id {
    hidden: yes
    type: string
    sql: ${TABLE}.anon_report_id ;;
    description: "Unique identifier of the report"
  }

  dimension: organization_id {
    hidden: yes
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: organization_uuid {
    hidden: yes
    type: string
    sql: ${TABLE}.organization_uuid ;;
    description: "The UUID of each organization in the Deel platform."
  }

  dimension: anon_report_organization_id {
    hidden: yes
    type: string
    sql: ${TABLE}.anon_report_organization_id ;;
    description: "Organization ID of the report"
  }

  dimension: anon_report_case_manager_id {
    type: string
    sql: ${TABLE}.anon_report_case_manager_id ;;
    description: "Case Manager ID of the report"
  }

  dimension: message_kind {
    type: string
    sql: ${TABLE}.message_kind ;;
    description: "Kind of message sent"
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
    description: "Date of record creation"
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
    description: "Date of record update"
  }

#}

}

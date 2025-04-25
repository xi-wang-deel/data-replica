view: fact_anon_reports {
  sql_table_name:
   -- if dev -- dev_analytics.extras.fact_anon_reports
   -- if prod -- analytics.extras.fact_anon_reports
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:04/25/25;;
## Updated date:04/25/25;;
## Description:'This table stores all the reports created through Anonymous Reporting';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: anon_report_id {
    type: string
    sql: ${TABLE}.anon_report_id ;;
    description: "Unique identifier of Report"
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
    description: "Anon Report organization reference id"
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Case ID of the report"
  }

  dimension: category_id {
    type: string
    sql: ${TABLE}.category_id ;;
    description: "Category ID of the report"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the Report"
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "Category (string) of the report"
  }

  dimension: recurrence_type {
    type: string
    sql: ${TABLE}.recurrence_type ;;
    description: "Recurrence type for report"
  }

  dimension_group: incident_date {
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
    sql: ${TABLE}.incident_date ;;
    description: "Date of the incident reported"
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
    description: "When the report was created"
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
    description: "When the report was updated"
  }

#}

}

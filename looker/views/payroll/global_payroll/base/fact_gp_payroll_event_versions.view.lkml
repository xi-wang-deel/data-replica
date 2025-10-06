view: fact_gp_payroll_event_versions {
  label: "fact_gp_payroll_event_versions"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_gp_payroll_event_versions
   -- if prod -- analytics.payroll.fact_gp_payroll_event_versions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 12/18/24;;
## Updated date: 12/18/24;;
## Description: 'Fact model with payroll version information of each payroll cycle, users with payroll actions and actions date.Only for Global Payroll';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_event_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event id"
  }

  dimension: submitted_by {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.submitted_by ;;
    description: "User ID of the user who submitted payroll"
  }

  dimension: approved_by {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.approved_by ;;
    description: "User ID of the user who approved payroll"
  }

  dimension: rejected_by {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.rejected_by ;;
    description: "User ID of the user who rejected payroll"
  }

  dimension: published_by {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.published_by ;;
    description: "User ID of the user who published payroll"
  }

  dimension: status {
    group_label: "Cycle Version Information"
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the payroll event version"
  }

  dimension: rejection_reason {
    group_label: "Cycle Version Information"
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "Reason for the payroll cycle version rejection"
  }

  dimension: version {
    group_label: "Cycle Version Information"
    type: number
    sql: ${TABLE}.version ;;
    description: "Version number of the payroll event"
  }

  dimension: submitter_email {
    group_label: "Cycle Version Information"
    type: string
    sql: ${TABLE}.submitter_email ;;
    description: "Payroll cycle submitter's email"
  }

  dimension: approver_email {
    group_label: "Cycle Version Information"
    type: string
    sql: ${TABLE}.approver_email ;;
    description: "Payroll cycle approver's email"
  }

  dimension: rejector_email {
    group_label: "Cycle Version Information"
    type: string
    sql: ${TABLE}.rejector_email ;;
    description: "Payroll cycle rejector's email"
  }

  dimension: publisher_email {
    group_label: "Cycle Version Information"
    type: string
    sql: ${TABLE}.publisher_email ;;
    description: "Payroll cycle publisher's email"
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
    description: "Timestamp when payroll cycle gets submitted"
  }

  dimension_group: approved_at {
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
    sql: ${TABLE}.approved_at ;;
    description: "Timestamp when payroll cycle gets approved"
  }

  dimension_group: rejected_at {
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
    sql: ${TABLE}.rejected_at ;;
    description: "Timestamp when payroll cycle gets rejected"
  }

  dimension_group: published_at {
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
    sql: ${TABLE}.published_at ;;
    description: "Timestamp when payroll cycle gets published"
  }

#}

}

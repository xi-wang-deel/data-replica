view: fact_payroll_tax_report_job_items {
  label: "Fact Payroll Tax Report Job Items"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_payroll_tax_report_job_items
    -- if prod -- analytics.payroll.fact_payroll_tax_report_job_items
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Payroll Data Team ;;
## Created date: 13-jun-2025;;
## Updated date: 13-jun-2025;;
## Description: 'Table containing records of individual tax report items;;'

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_tax_report_job_item_id {
    primary_key: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.payroll_tax_report_job_item_id ;;
    description: "Unique ID of the individual payroll tax report job item. Table PK"
  }

  dimension: legal_entity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "ID of the legal entity associated with the payroll tax report item"
  }

  dimension: legal_entity_public_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.legal_entity_public_id ;;
    description: "Public identifier for the legal entity"
  }

  dimension: payroll_event_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Unique identifier of the payroll cycle"
  }

  dimension: payroll_reconciliation_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.payroll_reconciliation_id ;;
    description: "ID linking to the payroll reconciliation process"
  }

  dimension: payroll_tax_report_job_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.payroll_tax_report_job_id ;;
    description: "Identifier of the payroll tax report job"
  }

  dimension: tax_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.tax_id ;;
    description: "Identifier for the specific tax entry related to the item"
  }

  dimension: tax_report_status {
    group_label: "Tax Report Fields"
    type: string
    sql: ${TABLE}.tax_report_status ;;
    description: "Processing status of the tax report item"
  }

  dimension: vendor {
    group_label: "Tax Report Fields"
    type: string
    sql: ${TABLE}.vendor ;;
    description: "Name of the third-party tax vendor"
  }

  dimension_group: created {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    group_label: "Tax Report Fields"
    sql: ${TABLE}.created_at ;;
    description: "Timestamp indicating when the tax report item was first created"
  }

  dimension_group: updated {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    group_label: "Tax Report Fields"
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp of the most recent update to the tax report item"
  }

#}

##################
#----MEASURES----#
##################

#{
  measure: count {
    label: "Count Tax Report Job Items"
    type: count
  }

#}

}

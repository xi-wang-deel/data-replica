view: fact_payroll_report_items {
  label: "fact_payroll_report_items"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_payroll_report_items
   -- if prod -- analytics.payroll.fact_payroll_report_items
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Payroll Team ;;
## Created date: 06/04/25;;
## Updated date: 07/10/25;;
## Description: Analytics model referencing the payroll report items used to input and calculate employee compensation. Available items depend on whether Payroll Components are set up for the entity and it can include various components like bonuses, allowances, expenses, etc.;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_report_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_report_item_id ;;
    description: "Identification of the payroll report item"
  }

  dimension: payroll_report_column_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_report_column_id ;;
    description: "Identification of payroll report column"
  }

  dimension: employment_payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.employment_payroll_event_id ;;
    description: "Identification of employment in payroll cycle"
  }

  dimension: last_change_by {
    type: string
    group_label: "Report Item Data"
    sql: ${TABLE}.last_change_by ;;
    description: "ID of user that did last change"
  }

  dimension: value {
    type: number
    group_label: "Report Item Data"
    sql: ${TABLE}.value ;;
    description: "May hold employee name and company name"
  }

  dimension: ytd_value {
    type: number
    group_label: "Report Item Data"
    sql: ${TABLE}.ytd_value ;;
    description: "Stores the year to date value for that given item"
  }

  dimension: source {
    type: string
    group_label: "Report Item Data"
    sql: ${TABLE}.source ;;
    description: "The source of the payroll report item. It could be:
- PLATFORM: changes done using UI operation. Could be manual and bulk edit and cannot differentiate them for now (June 4th)
- PUBLIC_API: changes done using third party integrations, embedded payroll, etc
- EXTERNAL_INTEGRATION: changes done using integrations build by the integrations team
- RECURRING_AUTOMATION: changes done using recurring items created by the platform"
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
    description: "Timestamp when the payroll report item record was created"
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
    description: "Timestamp when the payroll report item record was last updated"
  }

  dimension: qtd_value {
    group_label: "Report Item Data"
    description: "Stores the quarter to date value for that given item"
    type: number
    sql: ${TABLE}.qtd_value ;;
  }

  dimension: source_name {
    group_label: "Report Item Data"
    description: "Source identifier for the payroll report item (e.g. originating system or module or external integration)"
    type: string
    sql: ${TABLE}.source_name ;;
  }

  dimension: entry_method {
    group_label: "Report Item Data"
    description: "Method used to enter the payroll report item data (BULK_EDIT or MANUAL)"
    type: string
    sql: ${TABLE}.entry_method ;;
  }

  dimension: is_overwritten {
    group_label: "Flags"
    description: "If the payroll report item is overwritten"
    type: yesno
    sql: ${TABLE}.is_overwritten ;;
  }

#}

##################
#---DIMENSIONS---#
##################


#{

  measure: count {
    type: count
    label: "Count Payroll Report Items"
  }

#}

}

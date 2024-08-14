view: fact_deel_liability_report_items {
  label: "fact_deel_liability_report_items"
  sql_table_name:
   -- if dev -- sand_joaod_analytics.dbt_payroll.fact_deel_liability_report_items
   -- if prod -- analytics.dbt_payroll.fact_deel_liability_report_items
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Joao Ducatti ;;
## Created date: 08/13/24;;
## Updated date: 08/13/24;;
## Description: Model storing the data for items for every liability report created by Deel for EOR and GP payroll cycles;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: deel_liability_report_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_liability_report_item_id ;;
    description: "Reference to table employment.deel_liabilities_report_items"
  }

  dimension: deel_liability_report_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_liability_report_id ;;
    description: "Reference to table employment.deel_liabilities_reports"
  }

  dimension: third_party_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.third_party_id ;;
    description: "Reference to table employment.third_party"
  }

  dimension: payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Reference to employment.payroll_events table"
  }

  dimension: payroll_package_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_package_id ;;
    description: "Reference to public.payroll_packages table"
  }

  dimension: payroll_event_version {
    type: number
    group_label: "Payroll cycle information"
    sql: ${TABLE}.payroll_event_version ;;
    description: "Identification of the payroll event version. The highest number is the last version for each payroll cycle"
  }

  dimension: third_party_name {
    type: string
    group_label: "Liability report information"
    sql: ${TABLE}.third_party_name ;;
    description: "Name of third party to be paid"
  }

  dimension: third_party_payer {
    type: string
    group_label: "Liability report information"
    sql: ${TABLE}.third_party_payer ;;
    description: "The responsible to pay the third party that could be Deel or the client"
  }

  dimension: reference1 {
    type: string
    group_label: "Liability report information"
    sql: ${TABLE}.reference1 ;;
    description: "Reference1 name from admin"
  }

  dimension: reference2 {
    type: string
    group_label: "Liability report information"
    sql: ${TABLE}.reference2 ;;
    description: "Reference2 name from admin"
  }

  dimension: beneficiary_reference {
    type: string
    group_label: "Liability report information"
    sql: ${TABLE}.beneficiary_reference ;;
    description: ""
  }

  dimension: amount {
    type: string
    group_label: "Liability report information"
    sql: ${TABLE}.amount ;;
    description: "Liability amount, in local currency, to be paid by Client or Deel"
  }

  dimension: is_last_payroll_event_version {
    type: yesno
    group_label: "Payroll cycle information"
    sql: ${TABLE}.is_last_payroll_event_version ;;
    description: "YES if the liability report item comes from the liability report for the last payroll event version"
  }

  dimension: liability_item_due_date {
    type: date
    group_label: "Liability report information"
    sql: ${TABLE}.liability_item_due_date ;;
    description: "Liability item due date"
  }

  dimension_group: liability_report_created {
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
    sql: ${TABLE}.liability_report_created_at ;;
    description: "Timestamp for when the Deel liability report was created"
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  measure: count {
    type: count
    label: "# liability items"
    description: "Number of liability items"
  }

  measure: count_liability_report {
    type: count_distinct
    label: "# liability reports"
    sql: ${deel_liability_report_id} ;;
    description: "Number of liability reports"
  }

#}

}

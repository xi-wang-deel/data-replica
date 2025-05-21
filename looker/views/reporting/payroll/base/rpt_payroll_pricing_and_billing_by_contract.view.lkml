view: rpt_payroll_pricing_and_billing_by_contract {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_pricing_and_billing_by_contract
   -- if prod -- analytics.rpt_payroll.rpt_payroll_pricing_and_billing_by_contract
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:05/13/2025;;
## Updated date:05/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Reference to payroll event database"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: ""
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    group_label: "Payroll Dates"
    datatype: datetime
    sql: ${TABLE}.cycle_start_date ;;
    description: "Start date of payroll cycle"
  }

  dimension_group: cycle_end {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    group_label: "Payroll Dates"
    sql: ${TABLE}.cycle_end_date ;;
    description: "End date of payroll cycle"
  }

  dimension: cycle_state {
    type: string
    sql: ${TABLE}.cycle_state ;;
    description: "The state of payroll. It could be OPEN, LOCKED or CLOSED"
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}.payroll_event_type ;;
    description: "Indicates the type of payroll event"
  }

  dimension: invoice_oid {
    type: string
    sql: ${TABLE}.invoice_oid ;;
    description: "alphanumeric id (also used as slug name for invoice)"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Primary key"
  }

  dimension: invoice_status {
    type: string
    sql: ${TABLE}.invoice_status ;;
    description: "The status of the invoice. E.g, PAID."
  }

  dimension: invoice_type {
    type: string
    sql: ${TABLE}.invoice_type ;;
    description: "The type of the invoice"
  }

  dimension: invoice_line_item_description {
    type: string
    sql: ${TABLE}.invoice_line_item_description ;;
    description: "Invoice line item description, explaining what was the item on the invoice is for"
  }

  dimension: total_usd_ {
    type: number
    sql: ${TABLE}.total_usd ;;
    value_format: "$0.00"
    description: "The total amount of the invoice's line item in USD"
  }

  dimension: count_cycles_in_invoice {
    type: number
    sql: ${TABLE}.count_cycles_in_invoice ;;
    description: "The number of cycles that each invoice is charging"
  }

  dimension: contracts_in_cycle {
    type: number
    sql: ${TABLE}.contracts_in_cycle ;;
    description: "The count of contracts per cycle according to payroll processing database"
  }

  dimension: total_employees {
    type: number
    sql: ${TABLE}.total_employees ;;
    description: "Number of active employees in the legal entity in this cycle. STARTES and LEAVERS are count as active employee"
  }

  dimension: fee {
    type: number
    sql: ${TABLE}.fee ;;
    value_format: "$0"
    description: "fee per employee based on the legacy pricing or new pricing"
  }

  dimension: starters {
    type: number
    sql: ${TABLE}.starters ;;
    description: "Number of starting employees in the legal entity in this cycle, is null for off-cycle"
  }

  dimension: fee_starter {
    type: number
    sql: ${TABLE}.fee_starter ;;
    description: "Fee for handling onboarding pew new employee for an entity"
  }

  dimension: leavers {
    type: number
    sql: ${TABLE}.leavers ;;
    description: "Number of leaving employees in the legal entity in this cycle, is null for off-cycle"
  }

  dimension: fee_leaver {
    type: number
    sql: ${TABLE}.fee_leaver ;;
    description: "Fee for handling termination per employee for an entity"
  }

  dimension: expected_total_fee_per_cycle {
    type: number
    sql: case when ${is_minimum_monthly_fee} = true then ${minimum_monthly_fee} else ${TABLE}.expected_total_fee_per_cycle end;;
    value_format: "$0.00"
    description: "expected total fee per cycle calculated using the billing inputs"
  }

  dimension: minimum_monthly_fee {
    type: number
    sql: ${TABLE}.minimum_monthly_fee ;;
    description: "Minimal monthly fee for a global payroll entity"
  }

  dimension: is_minimum_monthly_fee {
    type: yesno
    sql: ${TABLE}.is_minimum_monthly_fee ;;
    description: "TRUE if the fee was the monthly minimum fee"
  }

  dimension: avg_per_emp_invoice {
    type: number
    sql: ${TABLE}.avg_per_emp_invoice ;;
    value_format: "$0.00"
    description: "The average amount of invoiced charge per employee per cycle"
  }

  dimension: avg_fee_per_employee {
    type: number
    sql: ${TABLE}.avg_fee_per_employee ;;
    value_format: "$0.00"
    description: "The average amount of fee per employee in pricing"
  }

  dimension: amount_per_cycle_ {
    type: number
    sql: ${total_usd_}/${count_cycles_in_invoice} ;;
    description: "The total amount of the invoice's line item in USD divided by the number of cycles in the invoice"
    value_format: "$###,###"
  }

  dimension: expected_total_fee_per_invoice {
    type: number
    sql: ${expected_total_fee_per_cycle}/${count_cycles_in_invoice} ;;
    description: "expected total fee per invoice calculated using the billing inputs"
  }

##################
#----MEASURES----#
##################


  measure: total_usd {
    type: sum
    sql: ${total_usd_} ;;
    description: "The total amount of the invoice's line item in USD"
    value_format: "$###,###"
  }

  measure: amount_per_cycle {
    type: sum
    sql: ${amount_per_cycle_} ;;
    description: "The total amount of the invoice's line item in USD divided by the number of cycles in the invoice"
    value_format: "$###,###"
  }

  measure: expected_total_fee{
    type: sum
    sql: ${expected_total_fee_per_invoice} ;;
    description: "The expected amount we would charge based on the GP invoice inputs"
    value_format: "$###,###"
  }




#}

}

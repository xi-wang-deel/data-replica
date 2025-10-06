include: "../base/dim_invoice_attributes.view.lkml"

view: +dim_invoice_attributes {

##################
#---DIMENSIONS---#
##################

  dimension: is_paid_on_time {
    type: yesno
    sql: case when ${days_paid_before_due} >= 0 then true else false end ;;
    description: "Payment initiated before < first_due_date (min due_date of child invoices)"
  }

  dimension: days_paid_before_due_cutoff {
    description: "Grouping category for days paid before due cutoff"
    type: string
    sql: case
          when ${days_paid_before_due} > 0 then '1) before due date'
          when ${days_paid_before_due} = 0 then '2) on due date'
          else '3) after due date'
        end ;;
  }

  dimension: days_received_before_estimated_group {
    description: "Grouping category for days received before estimation"
    type: string
    sql: case
          when ${days_received_before_estimated} > 0 then '1) before estimation'
          when ${days_received_before_estimated} = 0 then '2) on estimation'
          when ${days_received_before_estimated} < 0 then '3) after estimation'
          when ${days_received_before_estimated} is null and ${estimated_settlement_date} < current_date() then '3) after estimation'
          else '4) estimation not due'
        end ;;
  }

  ##################
  #---MEASURES---#
  ##################

  measure: count_not_late_paid {
    description: "Count of invoices where days_paid_before_due >= 0"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [is_paid_on_time: "yes"]
    drill_fields: [fact_invoices.detail*]
  }

  measure: count_late_payer_organization {
    description: "Distinct count of organization_id when days_paid_before_due < 0"
    type: count_distinct
    sql: case
          when ${days_paid_before_due} < 0 then ${organization_id}
        end;;
    drill_fields: [fact_invoices.detail*]
  }

  measure: count_eor_invoices {
    description: "Count of invoices where is_eor_invoice = Yes"
    type: sum
    sql: case
          when ${is_eor_invoice} then 1
          else 0
        end;;
    drill_fields: [fact_invoices.detail*]
  }

  measure: count_perfectly_paid_invoices {
    description: "Count of paid parent invoices that: automated, paid on-time and with actual amount = payment amount"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [is_perfectly_paid_parent_invoice: "yes"]
    drill_fields: [fact_invoices.detail*]
  }

  measure: pct_perfectly_paid_invoices {
    type: number
    sql: DIV0(${count_perfectly_paid_invoices}, ${count});;
    drill_fields: [fact_invoices.detail*]
    value_format_name: percent_1
    description: "% of paid parent invoices that: automated, paid on-time and with actual amount = payment amount"
  }

  measure: pct_on_time_paid_invoices {
    type: number
    sql: DIV0(${count_not_late_paid}, ${count});;
    drill_fields: [fact_invoices.detail*]
    value_format_name: percent_1
    description: "% of paid parent invoices that paid on-time"
  }

  measure: count_received_before_estimation {
    description: "Count of invoices where days_received_before_estimated > 0"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [days_received_before_estimated_group: "1) before estimation"]
  }

  measure: count_received_on_estimation {
    description: "Count of invoices where days_received_before_estimated = 0"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [days_received_before_estimated_group: "2) on estimation"]
  }

  measure: count_received_after_estimation {
    description: "Count of invoices where days_received_before_estimated < 0 or not received yet and estimated settlement date is due"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [days_received_before_estimated_group: "3) after estimation"]
  }

}

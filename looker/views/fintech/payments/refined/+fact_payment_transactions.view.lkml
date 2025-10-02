include: "../base/fact_payment_transactions.view.lkml"
view: +fact_payment_transactions {

##################
#---VIEW ADMIN---#
##################

## Owner:'Antonin Janmot' ;;
## Created date: 2025-09-02 ;;
## Updated date: 2025-09-02 ;;
## Description: 'Payment transaction reconciliations' ;;


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{
set: detail {
    fields: [
      payment_transaction_id,
      provider,
      type,
      payment_type,
      amount,
      amount_usd,
      currency,
      fx_rate,
      review_status,
      created_time,
      first_status_change_by_agent_time,
      status_changed_by_agent_to_completed_time,
      hours_to_first_status_change_by_agent,
      hours_to_completed_by_agent
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#######################
#  CUSTOM DIMENSIONS  #
#######################


  dimension: first_status_change_by_agent_dynamic_timeframe {
      type: string
      sql:
      CASE
      WHEN {% parameter timeframe_picker %} = 'Date' THEN ${first_status_change_by_agent_date}
      WHEN {% parameter timeframe_picker %} = 'Week' THEN ${first_status_change_by_agent_week}
      WHEN {% parameter timeframe_picker %} = 'Month' THEN ${first_status_change_by_agent_month}
      WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${first_status_change_by_agent_quarter}
      END ;;
      description: "Dynamic timeframe allowing date agregation in filters - first_status_change_by_agent."
    }

  dimension: created_dynamic_timeframe {
    type: string
    sql: CASE WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
            WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
            WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
            WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
            END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created."
  }

  dimension: is_payment_allocated {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(${fact_payments_transaction_allocations.invoice_id} is not null, true, false) ;;
    description: "Indicates if this payment has been allocated."
  }

  dimension: is_allocated_deel_ref_in_description {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(${description} ilike CONCAT('%', ${fact_payments_transaction_allocations.invoice_ref}, '%'), true, false) ;;
    description: "Indicates if allocated deel's ref is in the description"
  }

  dimension: has_more_than_1_invoice_allocated {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(${fact_payments_transaction_allocations.count_invoices_allocated} > 1, true, false) ;;
    description: "Indicates if the invoice has more than 1 invoice allocated"
  }

  dimension: has_inv_prefix_in_description {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(${description} ilike '%INV-%' or ${description} ilike '%INV%202%', true, false) ;;
    description: "Indicates if the description has INV- prefix inside"
  }

  dimension: has_eft_credit_or_real_time_payment_in_description {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(${description} in ('EFT CREDIT', 'REAL TIME PAYMENT'), true, false) ;;
    description: "Indicates if the description has EFT CREDIT or REAL TIME PAYMENT."
  }

  dimension: has_another_deel_ref_in_description {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(RLIKE(${description}, '.*DEEL[A-Z0-9]{6}.*'), true, false) ;;
    description: "Indicates if the description has another deel ref in the description"
  }

  dimension: is_paygroup_invoice {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(${fact_payments_transaction_allocations.is_paygroup_invoice} = true, true, false) ;;
    description: "Indicates if the invoice is part paygroup."
  }

  dimension: has_s_in_description {
    type: yesno
    group_label: "Manual review booleans"
    sql: iff(${description} ilike '%S-%' or ${description} ilike '%S%202%', true, false) ;;
    description: "Indicates if there is S- in the description"
  }

  dimension: manual_review_mapping {
    type: string
    sql: case
            when ${is_manually_reviewed} = false then '0. Automatically reviewed'
            when ${is_payment_allocated} = false then '1. Payment not allocated'
            when ${is_allocated_deel_ref_in_description} = true then '2. Deel ref in description'
            when ${has_more_than_1_invoice_allocated} = true then '3. More than 1 invoice allocated'
            when ${has_inv_prefix_in_description} = true then '4. INV- prefix in description'
            when ${has_eft_credit_or_real_time_payment_in_description} = true then '5. EFT CREDIT or REAL TIME PAYMENT in description'
            when ${has_another_deel_ref_in_description} = true then '6. Different deel ref in description'
            when ${is_paygroup_invoice} = true then '7. Paygroup invoice'
            when ${has_s_in_description} = true then '8. S- prefix in description'
            else '9. No reason mapped'
         end ;;
    description: "Manual review mapping"
  }


#######################
#      MEASURES       #
#######################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: sum_transactions_amount {
    type: sum
    precision: 2
    sql: ${amount};;
    drill_fields: [detail*]
  }

  measure: sum_transactions_amount_usd {
    type: sum
    sql: ${amount_usd};;
    value_format_name: usd
    drill_fields: [detail*]
    description: "Sum payment transaction amount in USD, using the converion rate from int_forex."
  }


  measure: count_distinct_accounts {
    type: count_distinct
    sql:  ${account} ;;
  }

  measure: count_distinct_currency {
    type: count_distinct
    sql:  ${currency} ;;
  }

  measure: count_completed_by_agent {
    type: count
    filters: [hours_to_completed_by_agent: ">=0"]
    drill_fields: [detail*]
  }

  measure: count_completed_by_agent_sla_breached {
    type: count
    filters: [is_completed_duration_sla_breached: "true"]
    drill_fields: [detail*]
  }

  measure: pct_completed_by_agent_sla_breached {
    type: number
    sql: ${count_completed_by_agent_sla_breached} / nullif(${count_completed_by_agent}, 0) ;;
    value_format: "0.00%"
    drill_fields: [detail*]
  }

  measure: avg_hours_to_completed_by_agent {
    type: average
    sql: ${hours_to_completed_by_agent} ;;
    filters: [hours_to_completed_by_agent: ">=0"]
    value_format: "0.0"
    drill_fields: [detail*]
  }

  measure: avg_hours_to_first_status_change_by_agent {
    type: average
    sql: ${hours_to_first_status_change_by_agent} ;;
    filters: [hours_to_first_status_change_by_agent: ">=0"]
    value_format: "0.0"
    drill_fields: [detail*]
  }

  measure: p95_hours_to_first_status_change_by_agent {
  type: percentile
  percentile: 95
  sql: ${hours_to_first_status_change_by_agent} ;;
  value_format: "0.0"
  filters: [hours_to_first_status_change_by_agent: ">=0"]
}

  measure: median_hours_to_completed_by_agent {
    type: number
    sql: median(${hours_to_completed_by_agent}) ;;
    value_format: "0.0"
    drill_fields: [detail*]
  }

  measure: median_hours_to_first_status_change_by_agent {
    type: number
    sql: median(${hours_to_first_status_change_by_agent}) ;;
    value_format: "0.0"
    drill_fields: [detail*]
  }

  measure: count_manually_reviewed_transactions {
    type: count_distinct
    sql: ${payment_transaction_id} ;;
    filters: [is_manually_reviewed: "true"]
    description: "The number of manually reviewed payment transactions"
  }

  measure: pct_manually_reviewed_transactions {
    type: number
    sql: ${count_manually_reviewed_transactions}/${count} ;;
    description: "The share of manually reviewed payment transactions"
  }
}
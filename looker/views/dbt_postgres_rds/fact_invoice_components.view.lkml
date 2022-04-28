view: fact_invoice_components {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_INVOICE_COMPONENTS"
    ;;

  dimension: actual_amount_paid {
    type: number
    value_format_name: id
    sql: ${TABLE}."ACTUAL_AMOUNT_PAID" ;;
  }

  dimension: adjustment {
    type: number
    sql: ${TABLE}."ADJUSTMENT" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_usd {
    type: number
    value_format: "$0.00"
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: approval_required_reason {
    type: string
    sql: ${TABLE}."APPROVAL_REQUIRED_REASON" ;;
  }

  dimension: automation_rule_id {
    type: number
    sql: ${TABLE}."AUTOMATION_RULE_ID" ;;
  }

  dimension: autopay_rule_id {
    type: number
    sql: ${TABLE}."AUTOPAY_RULE_ID" ;;
  }

  dimension: beneficiary_details {
    type: string
    sql: ${TABLE}."BENEFICIARY_DETAILS" ;;
  }

  dimension: cancellation_reason {
    type: string
    sql: ${TABLE}."CANCELLATION_REASON" ;;
  }

  dimension_group: cancelled {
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
    sql: CAST(${TABLE}."CANCELLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: charge_back {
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
    sql: CAST(${TABLE}."CHARGE_BACK" AS TIMESTAMP_NTZ) ;;
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: contractor_tx_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_TX_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: currency_rates {
    type: string
    sql: ${TABLE}."CURRENCY_RATES" ;;
  }

  dimension: deel_fee {
    type: number
    sql: ${TABLE}."DEEL_FEE" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: eor_team_id {
    type: number
    sql: ${TABLE}."EOR_TEAM_ID" ;;
  }

  dimension: exchange_fee {
    type: number
    sql: ${TABLE}."EXCHANGE_FEE" ;;
  }

  dimension: exchange_fees {
    type: string
    sql: ${TABLE}."EXCHANGE_FEES" ;;
  }

  dimension: external_transaction_id {
    type: string
    sql: ${TABLE}."EXTERNAL_TRANSACTION_ID" ;;
  }

  dimension: fee {
    type: number
    sql: ${TABLE}."FEE" ;;
  }

  dimension: filename {
    type: string
    sql: ${TABLE}."FILENAME" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
    primary_key: yes
  }

  dimension: invoice_oid {
    type: string
    sql: ${TABLE}."INVOICE_OID" ;;
  }

  dimension: is_auto {
    type: yesno
    sql: ${TABLE}."IS_AUTO" ;;
  }

  dimension: is_early_paid {
    type: yesno
    group_label: "Early Payout"
    sql: ${TABLE}."IS_EARLY_PAID" ;;
  }

  dimension: is_paid_to_contractor {
    type: yesno
    sql: ${TABLE}."IS_PAID_TO_CONTRACTOR" ;;
  }

  dimension_group: issued {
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
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: money_received {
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
    sql: ${TABLE}."MONEY_RECEIVED_AT" ;;
  }

  dimension_group: paid {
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
    sql: ${TABLE}."PAID_AT" ;;
  }

  dimension_group: released_by {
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
    sql: ${TABLE}."RELEASED_BY_DATE" ;;
  }

  dimension: payment_amount {
    type: number
    sql: ${TABLE}."PAYMENT_AMOUNT" ;;
  }

  dimension: payment_currency {
    type: string
    sql: ${TABLE}."PAYMENT_CURRENCY" ;;
  }

  dimension: payment_fees {
    type: string
    sql: ${TABLE}."PAYMENT_FEES" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: payment_method_fees {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD_FEES" ;;
  }

  dimension: payment_method_id {
    type: number
    sql: ${TABLE}."PAYMENT_METHOD_ID" ;;
  }

  dimension_group: period_end {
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
    sql: ${TABLE}."PERIOD_END" ;;
  }

  dimension_group: period_start {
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
    sql: ${TABLE}."PERIOD_START" ;;
  }

  dimension: preserve {
    type: yesno
    sql: ${TABLE}."PRESERVE" ;;
  }

  dimension: reactivated_invoice_id {
    type: number
    sql: ${TABLE}."REACTIVATED_INVOICE_ID" ;;
  }

  dimension: real_invoice_id {
    type: number
    sql: ${TABLE}."REAL_INVOICE_ID" ;;
  }

  dimension: ref {
    type: string
    sql: ${TABLE}."REF" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: terminate_contract_after_payment {
    type: yesno
    sql: ${TABLE}."TERMINATE_CONTRACT_AFTER_PAYMENT" ;;
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: invoice_updated_after_25th {
    type: yesno
    sql: ${TABLE}."INVOICE_UPDATED_AFTER_25TH" ;;
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: fx_rate_payment {
    type: number
    sql: ${TABLE}."FX_RATE_PAYMENT" ;;
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension_group: first_due_date {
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
    sql: ${TABLE}."FIRST_DUE_DATE" ;;
  }

  dimension_group: last_due_date {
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
    sql: ${TABLE}."LAST_DUE_DATE" ;;
  }

  ########################
  #Hourly Report Pivoted Dimensions
  ########################
  dimension: accrued_holiday {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ACCRUED_HOLIDAY" ;;
  }

  dimension: additional_fee {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ADDITIONAL_FEE" ;;
  }

  dimension: allowance {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ALLOWANCE" ;;
  }

  dimension: bonus {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."BONUS" ;;
  }

  dimension: commission {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."COMMISSION" ;;
  }

  dimension: deduction {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."DEDUCTION" ;;
  }

  dimension: deposit {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."DEPOSIT" ;;
  }

  dimension: employer_cost {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."EMPLOYER_COST" ;;
  }

  dimension: expense {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."EXPENSE" ;;
  }

  dimension: health_allowance {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_ALLOWANCE" ;;
  }

  dimension: health_benefit {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
  }

  dimension: health_insurance_fee {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_INSURANCE_FEE" ;;
  }

  dimension: management_fee {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."MANAGEMENT_FEE" ;;
  }

  dimension: management_fee_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  dimension: offcycle {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OFFCYCLE" ;;
  }

  dimension: other {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OTHER" ;;
  }

  dimension: overtime {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OVERTIME" ;;
  }

  dimension: pension {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."PENSION" ;;
  }

  dimension: pro_rata {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."PRO_RATA" ;;
  }

  dimension: refund {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."REFUND" ;;
  }

  dimension: severance {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SEVERANCE" ;;
  }

  dimension: signing_bonus {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SIGNING_BONUS" ;;
  }

  dimension: signing_bonus_employer_cost {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SIGNING_BONUS_EMPLOYER_COST" ;;
  }

  dimension: task {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."TASK" ;;
  }

  dimension: vat {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."VAT" ;;
  }

  dimension: witholding_tax {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."WITHOLDING_TAX" ;;
  }

  dimension: work_salary {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."WORK" ;;
  }

  dimension: shield_service {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SHIELD_SERVICE" ;;
  }

  dimension: milestone {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."MILESTONE" ;;
  }


  dimension: transformed_contract_oid {
    type: string
    sql: ${TABLE}."TRANSFORMED_CONTRACT_OID" ;;
  }

  dimension: outstanding_balance_payment_id {
    type: number
    sql: ${TABLE}."OUTSTANDING_BALANCE_PAYMENT_ID" ;;
  }

  dimension: transformed_contractor_profile_id {
    type: number
    sql: ${TABLE}."TRANSFORMED_CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: transformed_client_profile_id {
    type: number
    sql: ${TABLE}."TRANSFORMED_CLIENT_PROFILE_ID" ;;
  }

  dimension: current_overdue_category {
    type: string
    sql: ${TABLE}."CURRENT_OVERDUE_CATEGORY" ;;
  }

  dimension: early_payout_fee {
    type: number
    group_label: "Early Payout"
    sql: abs(${TABLE}."EARLY_PAYOUT_FEE") ;;
    description: " Early Payout Fee"
  }

  dimension: early_payout_fee_USD {
    type: number
    group_label: "Early Payout"
    sql: abs(round(${TABLE}."EARLY_PAYOUT_FEE_USD",2)) ;;
    description: " Early Payout Fee in USD"
  }

  ########################
  # CUSTOM DIMENSIONS
  ########################

  dimension: time_from_issued {
    type: number
    label: "In days"
    group_label: "Time from issued"
    sql: datediff(day, ${issued_date}, CURRENT_DATE()) ;;
  }

  dimension: time_from_created {
    type: number
    label: "In days"
    group_label: "Time from created"
    sql: datediff(day, ${created_date}, CURRENT_DATE()) ;;
  }

  dimension: is_updated_after_25th {
    type: yesno
    sql: date_part(day,${updated_raw}) >= 25 ;;
  }

  dimension: days_paid_before_due {
    type: number
    sql: datediff(day, ${paid_time}, ${first_due_date_time}) ;;
  }

  dimension: days_paid_after_issue_and_review_cutoff {
    type:  string
    sql: case
          when datediff(day, ${issued_time}, ${paid_time}) < 0 then '1) before issue date'
          when datediff(day, ${issued_time}, ${paid_time}) < ${dim_team.invoicereviewdays} then '2) early (during review period)'
          when datediff(day, ${issued_time}, ${paid_time}) = ${dim_team.invoicereviewdays} then '3) on-time'
          else '4) late (review period ended)'
        end ;;
  }

  dimension: days_paid_before_due_cutoff {
    type: string
    sql: case
          when datediff(day, ${paid_time}, ${first_due_date_time}) > 0 then '1) before due date'
          when datediff(day, ${paid_time}, ${first_due_date_time}) = 0 then '2) on due date'
          else '3) after due date'
        end ;;
  }

  ########################
  # MEASURES
  ########################

  measure: count {
    type: count
    drill_fields: [invoice_id, type,filename]
  }

  measure: active_contracts {
    type: count_distinct
    sql:  ${contract_id} ;;
  }

  measure: sum_amount {
    type: sum
    sql:  ${amount} ;;
  }

  measure: sum_amount_usd {
    type: sum
    value_format: "$0.00"
    sql:  ${amount_usd} ;;
  }

  measure: count_not_late_paid {
    type: sum
    sql: case
          when ${days_paid_before_due} >= 0 then 1
          else 0
        end;;
    drill_fields: [invoice_id, type]
  }

####################################
# Hourly Report Pivoted Measures #
####################################
  measure: sum_accrued_holiday {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${accrued_holiday} ;;
    drill_fields: [invoice_id, type, accrued_holiday]
  }

  measure: sum_additional_fee {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${additional_fee} ;;
    drill_fields: [invoice_id, type, additional_fee]
  }

  measure: sum_allowance {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${allowance} ;;
    drill_fields: [invoice_id, type, allowance]
  }

  measure: sum_bonus {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${bonus} ;;
    drill_fields: [invoice_id, type, bonus]
  }

  measure: sum_commission {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${commission} ;;
    drill_fields: [invoice_id, type, commission]
  }

  measure: sum_deduction {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deduction} ;;
    drill_fields: [invoice_id, type, deduction]
  }

  measure: sum_deposit {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deposit} ;;
    drill_fields: [invoice_id, type, deposit]
  }

  measure: sum_employer_cost {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${employer_cost} ;;
    drill_fields: [invoice_id, type, employer_cost]
  }

  measure: sum_expense {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${expense} ;;
    drill_fields: [invoice_id, type, expense]
  }

  measure: sum_health_allowance {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_allowance} ;;
    drill_fields: [invoice_id, type, health_allowance]
  }

  measure: sum_health_benefit {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_benefit} ;;
    drill_fields: [invoice_id, type, health_benefit]
  }

  measure: sum_health_insurance_fee {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_insurance_fee} ;;
    drill_fields: [invoice_id, type, health_insurance_fee]
  }

  measure: sum_management_fee {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${management_fee} ;;
    drill_fields: [invoice_id, type, management_fee]
  }

  measure: sum_management_fee_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${management_fee_usd} ;;
    drill_fields: [invoice_id, type, management_fee_usd]
  }

  measure: sum_offcycle {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${offcycle} ;;
    drill_fields: [invoice_id, type, offcycle]
  }

  measure: sum_other {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${other} ;;
    drill_fields: [invoice_id, type, other]
  }

  measure: sum_overtime {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${overtime} ;;
    drill_fields: [invoice_id, type, overtime]
  }

  measure: sum_pension {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pension} ;;
    drill_fields: [invoice_id, type, pension]
  }

  measure: sum_pro_rata {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pro_rata} ;;
    drill_fields: [invoice_id, type, pro_rata]
  }

  measure: sum_refund {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${refund} ;;
    drill_fields: [invoice_id, type, refund]
  }

  measure: sum_severance {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${severance} ;;
    drill_fields: [invoice_id, type, severance]
  }

  measure: sum_signing_bonus {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus} ;;
    drill_fields: [invoice_id, type, signing_bonus]
  }

  measure: sum_signing_bonus_employer_cost {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus_employer_cost} ;;
    drill_fields: [invoice_id, type, signing_bonus_employer_cost]
  }

  measure: sum_task {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${task} ;;
    drill_fields: [invoice_id, type, task]
  }

  measure: sum_vat {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${vat} ;;
    drill_fields: [invoice_id, type, vat]
  }

  measure: sum_witholding_tax {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${witholding_tax} ;;
    drill_fields: [invoice_id, type, witholding_tax]
  }

  measure: sum_work_salary {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${work_salary} ;;
    drill_fields: [invoice_id, type, work_salary]
  }

  measure: sum_shield_service {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${shield_service} ;;
    drill_fields: [invoice_id, type, shield_service]
  }

  measure: sum_milestone {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${milestone} ;;
    drill_fields: [invoice_id, type, milestone]
  }


  measure: sum_early_payout_fee {
    type: sum
    group_label: "Early Payout - measures"
    sql: ${early_payout_fee} ;;
    drill_fields: [invoice_id, early_payout_fee, early_payout_fee_USD, amount, amount_usd ]
  }

  measure: sum_early_payout_fee_USD {
    type: sum
    group_label: "Early Payout - measures"
    sql: ${early_payout_fee_USD} ;;
    drill_fields: [invoice_id, early_payout_fee, early_payout_fee_USD, amount, amount_usd ]
  }

}

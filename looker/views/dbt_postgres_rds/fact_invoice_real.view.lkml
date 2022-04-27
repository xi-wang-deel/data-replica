view: fact_invoice_real {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_INVOICE_REAL"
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
  
  dimension: fx_rate {
    type: number
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: fx_rate_payment {
    type: number
    sql: ${TABLE}."FX_RATE_PAYMENT" ;;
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

  dimension: is_autopay {
    type: yesno
    sql: ${contract_id} = -223 ;;
  }

  dimension: is_direct_debit {
    type: yesno
    sql: ${payment_method} not in ('stripe_card','transferwise','bank_transfer','mercury_wire');;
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

  dimension: time_from_paid {
    type: number
    label: "In days"
    group_label: "Time from paid"
    sql: datediff(day, ${created_date}, CURRENT_DATE()) ;;
  }

  dimension: time_to_process {
    type: number
    label: "In hours"
    group_label: "Time to process"
    sql: datediff(minute, ${paid_time}, ${money_received_time}) / 60 ;;
  }

  dimension: payment_method_is_manual_or_direct_debit {
    type: string
    sql:  case when ${payment_method} in ('stripe_card','transferwise','bank_transfer','mercury_wire') then 'manual'
          else 'direct_debit'
    end   ;;
    description: "Indicates if payment was manual or direct debit"
  }

  dimension: days_paid_before_due {
    type: number
    sql: datediff(day, ${paid_time}, ${first_due_date_time}) ;;
  }

  dimension: total_saas_fee_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_SAAS_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_custom_domain_fee_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CUSTOM_DOMAIN_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_equipment_fee_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_EQUIPMENT_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_dpa_fee_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DPA_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_outstanding_balance_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_OUTSTANDING_BALANCE_LOCAL_CURRENCY" ;;
  }

  dimension: total_deel_premium_fee_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_PREMIUM_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_deel_fees_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_FEES_LOCAL_CURRENCY" ;;
  }

  dimension: total_contractor_services_local_currency {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CONTRACTOR_SERVICES_LOCAL_CURRENCY" ;;
  }

  dimension: total_saas_fee_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_SAAS_FEE_USD" ;;
  }

  dimension: total_custom_domain_fee_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CUSTOM_DOMAIN_FEE_USD" ;;
  }

  dimension: total_equipment_fee_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_EQUIPMENT_FEE_USD" ;;
  }

  dimension: total_dpa_fee_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DPA_FEE_USD" ;;
  }

  dimension: total_outstanding_balance_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_OUTSTANDING_BALANCE_USD" ;;
  }

  dimension: total_deel_premium_fee_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_PREMIUM_FEE_USD" ;;
  }

  dimension: total_deel_fees_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_FEES_USD" ;;
  }

  dimension: total_contractor_services_usd {
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CONTRACTOR_SERVICES_USD" ;;
  }

  ########################
  # MEASURES
  ########################

  measure: count {
    type: count
    drill_fields: [invoice_id, type,filename]
  }

  measure: count_cancelled {
    type: sum
    sql: case
            when ${status} = 'cancelled' then 1
            else 0
          end;;
    drill_fields: [invoice_id, type]
  }

  measure: count_failed {
    type: sum
    sql: case
            when ${status} = 'failed' then 1
            else 0
          end;;
    drill_fields: [invoice_id, type]
  }

  measure: count_automated {
    type: sum
    sql: case
          when ${automation_rule_id} > 0 or ${automation_rule_id} = -202 then 1
          else 0
        end;;
    drill_fields: [invoice_id, type]
  }

  measure: count_autopay {
    type: sum
    sql: case
          when ${autopay_rule_id} in (6, 7) then 1
          else 0
        end;;
    drill_fields: [invoice_id, type]
  }

  measure: count_exact_paid {
    type: sum
    sql: case
          when ${actual_amount_paid} is null then 1
          else 0
        end;;
    drill_fields: [invoice_id, type]
  }

  measure: count_not_late_paid {
    type: sum
    sql: case
          when ${days_paid_before_due} >= 0 then 1
          else 0
        end;;
    drill_fields: [invoice_id, type]
  }

  measure: sum_amount {
    type: sum
    sql:  ${amount} ;;
  }

  measure: sum_amount_usd {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:  ${amount_usd} ;;
  }

  measure: average_amount_usd{
    type: average
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:  ${amount_usd} ;;
  }

  measure: average_time_to_process{
    type: average
    value_format: "0.00"
    sql: ${time_to_process};;
  }

  measure: hours_to_process_p10 {
    group_label: "Time to process [hours]"
    label: "p10"
    type: percentile
    percentile: 10
    value_format: "0.00"
    sql: ${time_to_process};;
  }

  measure: hours_to_process_p50 {
    group_label: "Time to process [hours]"
    label: "p50 (median)"
    type: median
    value_format: "0.00"
    sql: ${time_to_process};;
  }

  measure: hours_to_process_p90 {
    group_label: "Time to process [hours]"
    label: "p90"
    type: percentile
    percentile: 90
    value_format: "0.00"
    sql: ${time_to_process};;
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

view: tms_predictions {
  sql_table_name: "DBT_TREASURY"."TMS_PREDICTIONS"
    ;;

  dimension: client_healthcare_cost {
    type: number
    sql: ${TABLE}."CLIENT_HEALTHCARE_COST" ;;
  }

  dimension: contract_employer_cost {
    type: number
    sql: ${TABLE}."CONTRACT_EMPLOYER_COST" ;;
  }

  dimension_group: contract_end {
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
    sql: CAST(${TABLE}."CONTRACT_END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_legal_fee_amount {
    type: number
    sql: ${TABLE}."CONTRACT_LEGAL_FEE_AMOUNT" ;;
  }

  dimension: contract_management_fee {
    type: number
    sql: ${TABLE}."CONTRACT_MANAGEMENT_FEE" ;;
  }

  dimension: contract_monthly_salary {
    type: number
    sql: ${TABLE}."CONTRACT_MONTHLY_SALARY" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: contract_payin_pred_current_month {
    type: number
    sql: ${TABLE}."CONTRACT_PAYIN_PRED_CURRENT_MONTH" ;;
  }

  dimension: contract_payout_pred_current_month {
    type: number
    sql: ${TABLE}."CONTRACT_PAYOUT_PRED_CURRENT_MONTH" ;;
  }

  dimension: contract_severance_amount {
    type: number
    sql: ${TABLE}."CONTRACT_SEVERANCE_AMOUNT" ;;
  }

  dimension: contract_signing_bonus {
    type: number
    sql: ${TABLE}."CONTRACT_SIGNING_BONUS" ;;
  }

  dimension_group: contract_start {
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
    sql: CAST(${TABLE}."CONTRACT_START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension_group: current_month {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CURRENT_MONTH" ;;
  }

  dimension: employee_healthcare_cost {
    type: number
    sql: ${TABLE}."EMPLOYEE_HEALTHCARE_COST" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: health_benefit {
    type: number
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
  }

  dimension: invoice_payin_amount_current_month {
    type: number
    sql: ${TABLE}."INVOICE_PAYIN_AMOUNT_CURRENT_MONTH" ;;
  }

  dimension: invoice_payin_amount_last_3_months {
    type: number
    sql: ${TABLE}."INVOICE_PAYIN_AMOUNT_LAST_3_MONTHS" ;;
  }

  dimension: invoice_payin_notnull_last_3_months {
    type: number
    sql: ${TABLE}."INVOICE_PAYIN_NOTNULL_LAST_3_MONTHS" ;;
  }

  dimension: invoice_payin_pred_current_month {
    type: number
    sql: ${TABLE}."INVOICE_PAYIN_PRED_CURRENT_MONTH" ;;
  }

  dimension: invoice_payout_amount_current_month {
    type: number
    sql: ${TABLE}."INVOICE_PAYOUT_AMOUNT_CURRENT_MONTH" ;;
  }

  dimension: invoice_payout_amount_last_3_months {
    type: number
    sql: ${TABLE}."INVOICE_PAYOUT_AMOUNT_LAST_3_MONTHS" ;;
  }

  dimension: invoice_payout_notnull_last_3_months {
    type: number
    sql: ${TABLE}."INVOICE_PAYOUT_NOTNULL_LAST_3_MONTHS" ;;
  }

  dimension: invoice_payout_pred_current_month {
    type: number
    sql: ${TABLE}."INVOICE_PAYOUT_PRED_CURRENT_MONTH" ;;
  }

  dimension: payin_amount_forecast {
    type: number
    sql: ${TABLE}."PAYIN_AMOUNT_FORECAST" ;;
  }

  dimension: payin_forecast_type {
    type: string
    sql: ${TABLE}."PAYIN_FORECAST_TYPE" ;;
  }

  dimension: payout_amount_forecast {
    type: number
    sql: ${TABLE}."PAYOUT_AMOUNT_FORECAST" ;;
  }

  dimension: payout_forecast_type {
    type: string
    sql: ${TABLE}."PAYOUT_FORECAST_TYPE" ;;
  }

  dimension: payroll_payin_amount_current_month {
    type: number
    sql: ${TABLE}."PAYROLL_PAYIN_AMOUNT_CURRENT_MONTH" ;;
  }

  dimension: payroll_payout_amount_current_month {
    type: number
    sql: ${TABLE}."PAYROLL_PAYOUT_AMOUNT_CURRENT_MONTH" ;;
  }

  dimension: prorata_multipler {
    type: number
    sql: ${TABLE}."PRORATA_MULTIPLIER" ;;
  }

  dimension: total_adjustments {
    type: number
    sql: ${TABLE}."TOTAL_ADJUSTMENTS" ;;
  }

  dimension: total_payroll_payout {
    type: number
    sql: ${TABLE}."TOTAL_PAYROLL_PAYOUT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}

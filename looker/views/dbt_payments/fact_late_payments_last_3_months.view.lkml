view: fact_late_payments_last_3_months {
  sql_table_name: "DBT_PAYMENTS"."FACT_LATE_PAYMENTS_LAST_3_MONTHS"
    ;;

  dimension: account_owner {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER" ;;
  }

  dimension: csm {
    type: string
    sql: ${TABLE}."CSM" ;;
  }

  dimension: revenue_type {
    type: string
    sql: ${TABLE}."REVENUE_TYPE" ;;
  }

  dimension: last_due_date {
    label: "Last due date"
    type: string
    sql: ${TABLE}."LAST_DUE_DATE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: org_id {
    type: number
    sql: ${TABLE}."ORG_ID" ;;
  }

  dimension: paid_gmv_usd_month_0 {
    label: "Paid GMV USD - month 0"
    type: number
    sql: ${TABLE}."PAID_GMV_USD_MONTH_0" ;;
  }

  dimension: paid_gmv_usd_month_1 {
    label: "Paid GMV USD - month -1"
    type: number
    sql: ${TABLE}."PAID_GMV_USD_MONTH_1" ;;
  }

  dimension: paid_gmv_usd_month_historically {
    label: "Paid GMV USD - historically"
    type: number
    sql: ${TABLE}."PAID_GMV_USD_MONTH_HISTORICALLY" ;;
  }

  dimension: revenue_usd_month_0 {
    label: "Revenue USD - month 0"
    type: number
    sql: ${TABLE}."REVENUE_USD_MONTH_0" ;;
  }

  dimension: revenue_usd_month_1 {
    label: "Revenue USD - month -1"
    type: number
    sql: ${TABLE}."REVENUE_USD_MONTH_1" ;;
  }

  dimension: revenue_usd_month_historically {
    label: "Revenue USD - historically"
    type: number
    sql: ${TABLE}."REVENUE_USD_MONTH_HISTORICALLY" ;;
  }

  dimension: to_pay_gmv_month_0 {
    label: "To pay GMV - month 0"
    type: number
    sql: ${TABLE}."TO_PAY_GMV_MONTH_0" ;;
  }

  dimension: to_pay_gmv_month_1 {
    label: "To pay GMV - month -1"
    type: number
    sql: ${TABLE}."TO_PAY_GMV_MONTH_1" ;;
  }

  dimension: to_pay_gmv_month_historically {
    label: "To pay GMV - historically"
    type: number
    sql: ${TABLE}."TO_PAY_GMV_MONTH_HISTORICALLY" ;;
  }

  dimension: to_pay_late_gmv_month_0 {
    label: "To pay late GMV - month 0"
    type: number
    sql: ${TABLE}."TO_PAY_LATE_GMV_MONTH_0" ;;
  }

  dimension: to_pay_gmv_total {
    label: "To pay GMV - total"
    type: number
    sql: ${TABLE}."TO_PAY_GMV_TOTAL" ;;
  }

  dimension: paid_eor_deposit_0 {
    label: "Paid EOR deposit - month 0"
    type: number
    sql: ${TABLE}."PAID_EOR_DEPOSIT_0" ;;
  }

  dimension: paid_eor_deposit_1 {
    label: "Paid EOR deposit - month 1"
    type: number
    sql: ${TABLE}."PAID_EOR_DEPOSIT_1" ;;
  }

  dimension: paid_eor_deposit_historically {
    label: "Paid EOR deposit - historically"
    type: number
    sql: ${TABLE}."PAID_EOR_DEPOSIT_HISTORICALLY" ;;
  }

  measure: sum_paid_gmv_usd_month_0 {
    label: "Paid GMV USD - month 0"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${paid_gmv_usd_month_0} ;;
  }

  measure: sum_paid_gmv_usd_month_1 {
    label: "Paid GMV USD - month -1"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${paid_gmv_usd_month_1} ;;
  }

  measure: sum_paid_gmv_usd_month_historically {
    label: "Paid GMV USD - month historically"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${paid_gmv_usd_month_historically} ;;
  }

  measure: sum_revenue_usd_month_0 {
    label: "Revenue USD - month 0"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${revenue_usd_month_0} ;;
  }

  measure: sum_revenue_usd_month_1 {
    label: "Revenue USD - month -1"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${revenue_usd_month_1} ;;
  }

  measure: sum_revenue_usd_month_historically {
    label: "Revenue USD - historically"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${revenue_usd_month_historically} ;;
  }

  measure: sum_to_pay_gmv_month_0 {
    label: "To pay GMV - month 0"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${to_pay_gmv_month_0} ;;
  }

  measure: sum_to_pay_gmv_month_1 {
    label: "To pay GMV - month -1"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${to_pay_gmv_month_1} ;;
  }

  measure: sum_to_pay_gmv_month_historically {
    label: "To pay GMV - historically"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${to_pay_gmv_month_historically} ;;
  }

  measure: sum_to_pay_late_gmv_month_0 {
    label: "To pay late GMV - month 0"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${to_pay_late_gmv_month_0} ;;
  }

  measure: sum_paid_eor_deposit_0 {
    label: "Paid EOR deposit - month 0"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${paid_eor_deposit_0} ;;
  }

  measure: sum_paid_eor_deposit_1 {
    label: "Paid EOR deposit - month 1"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${paid_eor_deposit_1} ;;
  }

  measure: sum_paid_eor_deposit_historically {
    label: "Paid EOR deposit - historically"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${paid_eor_deposit_historically} ;;
  }

  measure: sum_to_pay_gmv_total {
    label: "To pay GMV - total"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    type: sum
    sql: ${to_pay_gmv_total} ;;
  }

  measure: pct_paid_month_0 {
    label: "Pct Paid - month 0"
    value_format: "0.0%"
    type: number
    sql: sum(${paid_gmv_usd_month_0})/nullif((sum(${to_pay_gmv_month_0}) + sum(${paid_gmv_usd_month_0})),0) ;;
  }
}


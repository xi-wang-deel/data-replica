view: rpt_payroll_forecast {
  sql_table_name:
   -- if dev -- dev_analytics.payroll.rpt_payroll_forecast
   -- if prod -- analytics.payroll.rpt_payroll_forecast
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Aleksandra Plentsova ;;
## Created date: 04/02/25;;
## Updated date: 04/02/25;;
## Description: View model with payroll payments forecast for the next 6 month relevant for EOR and GP ;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      contract_oid,
      legal_entity_id,
      organization_id,
      salary_currency

    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: reporting_month {
    type: time
    timeframes: [month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ACTIVE_MONTH";;
    description: "Reporting month"
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
    description: "Admin link to contract details"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Id of the contract"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
    description: "Oid of the contract"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
    description: "Contract type main, can be GP or EOR"
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
    description: "Contract country"
  }

  dimension_group: contract_end {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."END_DATE" ;;
    description: "End date of the contract"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
    description: "Id of the payroll legal entity"
  }

  dimension_group: liability_expected_pay {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LIABILITY_EXPECTED_PAY_DATE" ;;
    description: "Liablities expected pay date from liabilities calendar"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Id of the organization"
  }

  dimension: salary_currency {
    type: string
    sql: ${TABLE}."SALARY_CURRENCY" ;;
    description: "Salary currency from contracts data"
  }

  dimension_group: salary_expected_pay {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SALARY_EXPECTED_PAY_DATE" ;;
    description: "Expected pay date for the salary from payroll calendar"
  }

  dimension_group: contract_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_DATE" ;;
    description: "Contract start date"
  }

  dimension: is_new_contract {
    type: yesno
    sql: ${TABLE}."IS_NEW_CONTRACT" ;;
    description: "Is the contract new in the reporting month or not"
  }


 #}

##################
#----MEASURES----#
##################

#{
  measure: count_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
  }

  measure: sum_base_salary_fact_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Base Salary Fact LC"
    group_label: "Base salary Amounts"
    sql: ${TABLE}.base_salary_fact;;
  }

  measure: sum_base_salary_predict_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Base Salary Predict LC"
    group_label: "Base salary Amounts"
    sql: ${TABLE}.base_salary_predict;;
  }

  measure: sum_base_salary_predict_with_g2n_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Base Salary Predict with G2N LC"
    group_label: "Base salary Amounts"
    sql: ${TABLE}.base_salary_predict_with_g2n ;;
  }

  measure: sum_base_salary_fact_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Base Salary Fact USD"
    group_label: "Base salary Amounts"
    sql: ${TABLE}.base_salary_fact_usd ;;
  }

  measure: sum_base_salary_predict_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Base Salary Predict USD"
    group_label: "Base salary Amounts"
    sql: ${TABLE}.base_salary_predict_usd ;;
  }

  measure: sum_base_salary_predict_with_g2n_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Base Salary Predict with G2N USD"
    group_label: "Base salary Amounts"
    sql: ${TABLE}.base_salary_predict_with_g2n_usd ;;
  }

  measure: sum_gross_pay_fact_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Gross Pay Fact LC"
    group_label: "Gross Pay Amounts"
    sql: ${TABLE}.gross_pay_fact ;;
  }

  measure: sum_gross_pay_predict_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Gross Pay Predict LC"
    group_label: "Gross Pay Amounts"
    sql: ${TABLE}.gross_pay_predict ;;
  }

  measure: sum_gross_pay_predict_with_g2n_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Gross Pay Predict with G2N LC"
    group_label: "Gross Pay Amounts"
    sql: ${TABLE}.gross_pay_predict_with_g2n ;;
  }

  measure: sum_gross_pay_fact_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Gross Pay Fact USD"
    group_label: "Gross Pay Amounts"
    sql: ${TABLE}.gross_pay_fact_usd ;;
  }

  measure: sum_gross_pay_predict_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Gross Pay Predict USD"
    group_label: "Gross Pay Amounts"
    sql: ${TABLE}.gross_pay_predict_usd ;;
  }

  measure: sum_gross_pay_predict_with_g2n_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Gross Pay Predict with G2N USD"
    group_label: "Gross Pay Amounts"
    sql: ${TABLE}.gross_pay_predict_with_g2n_usd ;;
  }

  measure: sum_net_pay_fact_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Net Pay Fact LC"
    group_label: "Net Pay Amounts"
    sql: ${TABLE}.net_pay_fact ;;
  }

  measure: sum_net_pay_predict_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Net Pay Predict LC"
    group_label: "Net Pay Amounts"
    sql: ${TABLE}.net_pay_predict ;;
  }

  measure: sum_net_pay_predict_with_g2n_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Net Pay Predict with G2N LC"
    group_label: "Net Pay Amounts"
    sql: ${TABLE}.net_pay_predict_with_g2n ;;
  }

  measure: sum_net_pay_fact_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Net Pay Fact USD"
    group_label: "Net Pay Amounts"
    sql: ${TABLE}.net_pay_fact_usd ;;
  }

  measure: sum_net_pay_predict_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Net Pay Predict USD"
    group_label: "Net Pay Amounts"
    sql: ${TABLE}.net_pay_predict_usd ;;
  }

  measure: sum_net_pay_predict_with_g2n_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Net Pay Predict with G2N USD"
    group_label: "Net Pay Amounts"
    sql: ${TABLE}.net_pay_predict_with_g2n_usd ;;
  }

  measure: sum_liabilities_fact_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Liabilities Fact LC"
    group_label: "Liability Amounts"
    sql: ${TABLE}.liabilities_fact ;;
  }

  measure: sum_liabilities_predict_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Liabilities Predict LC"
    group_label: "Liability Amounts"
    sql: ${TABLE}.liabilities_predict ;;
  }

  measure: sum_liabilities_predict_with_g2n_lc {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Liabilities Predict with G2N LC"
    group_label: "Liability Amounts"
    sql: ${TABLE}.liabilities_predict_with_g2n ;;
  }

  measure: sum_liabilities_fact_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Liabilities Fact USD"
    group_label: "Liability Amounts"
    sql: ${TABLE}.liabilities_fact_usd ;;
  }

  measure: sum_liabilities_predict_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Liabilities Predict USD"
    group_label: "Liability Amounts"
    sql: ${TABLE}.liabilities_predict_usd ;;
  }

  measure: sum_liabilities_predict_with_g2n_usd {
    type: sum
    value_format: "0.00,,\" M\""
    label: "Liabilities Predict with G2N USD"
    group_label: "Liability Amounts"
    sql: ${TABLE}.liabilities_predict_with_g2n_usd ;;
  }

  dimension: abs_forecast_error_usd {
    type: number
    value_format_name: decimal_2
    label: "Forecasting Error for salary in USD"
    group_label: "Errors"
    sql: abs(${TABLE}.net_pay_predict_usd - ${TABLE}.net_pay_fact_usd) ;;
  }

  measure: weigthed_mape {
    type: number
    group_label: "Errors"
    description: "Weigthed MAPE on actual amount."
    value_format_name: percent_2
    sql: div0(sum(${abs_forecast_error_usd}), sum(${TABLE}.net_pay_fact_usd)) ;;
  }

#}

}

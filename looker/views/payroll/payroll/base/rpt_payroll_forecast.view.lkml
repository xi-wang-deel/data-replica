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

  dimension: base_salary_fact {
    type: number
    group_label: "Base Salary Amount"
    sql: ${TABLE}."BASE_SALARY_FACT" ;;
    description: "Fact base salary amount from G2N source"
  }

  dimension: base_salary_predict {
    type: number
    group_label: "Base Salary Amount"
    sql: ${TABLE}."BASE_SALARY_PREDICT" ;;
    description: "Base salary amount calculated as predict based on contract base salary"
  }

  dimension: base_salary_predict_with_g2n {
    type: number
    group_label: "Base Salary Amount"
    sql: ${TABLE}."BASE_SALARY_PREDICT_WITH_G2N" ;;
    description: "Base salary amount calculated as predict based on contract base salary or on G2N data if this available in the reporting month"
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

  dimension: gross_pay_fact {
    type: number
    group_label: "Gross Pay Amount"
    sql: ${TABLE}."GROSS_PAY_FACT" ;;
    description: "Fact gross salary amount from G2N source"
  }

  dimension: gross_pay_predict {
    type: number
    group_label: "Gross Pay Amount"
    sql: ${TABLE}."GROSS_PAY_PREDICT" ;;
    description: "Gross salary amount calculated as predict based on contract base salary + potential bonuses / expences etc."
  }

  dimension: gross_pay_predict_with_g2n {
    type: number
    group_label: "Gross Pay Amount"
    sql: ${TABLE}."GROSS_PAY_PREDICT_WITH_G2N" ;;
    description: "Gross salary amount calculated as predict based on contract base salary + potential bonuses / expences etc. or on G2N data if this available in the reporting month"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
    description: "Id of the payroll legal entity"
  }

  dimension: liabilities_fact {
    type: number
    group_label: "Liablities Amount"
    sql: ${TABLE}."LIABILITIES_FACT" ;;
    description: "Liabilities amount from G2N source"
  }

  dimension: liabilities_predict {
    type: number
    group_label: "Liablities Amount"
    sql: ${TABLE}."LIABILITIES_PREDICT" ;;
    description: "Liabilities amount predict as difference between gross_pay_predict and base_salary_predict"
  }

  dimension: liabilities_predict_with_g2n {
    type: number
    group_label: "Liablities Amount"
    sql: ${TABLE}."LIABILITIES_PREDICT_WITH_G2N" ;;
    description: "Liabilities amount predict based as difference between gross_pay_predict_with_g2n and base_salary_predict_with_g2n"
  }

  dimension_group: liability_expected_pay {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LIABILITY_EXPECTED_PAY_DATE" ;;
    description: "Liablities expected pay date from liabilities calendar"
  }

  dimension: net_pay_fact {
    type: number
    group_label: "Net Pay Amounts"
    sql: ${TABLE}."NET_PAY_FACT" ;;
    description: "Net pay amount from G2N source"
  }

  dimension: net_pay_predict {
    type: number
    group_label: "Net Pay Amount"
    sql: ${TABLE}."NET_PAY_PREDICT" ;;
    description: "Net payment amount predict based on gross_pay_predict and potential tax rate for the contract"
  }

  dimension: net_pay_predict_with_g2n {
    type: number
    group_label: "Net Pay Amounts"
    sql: ${TABLE}."NET_PAY_PREDICT_WITH_G2N" ;;
    description: "Net payment amount predict based on gross_pay_predict and potential tax rate for the contract or on G2N source if this available for reporting month"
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


 #}

##################
#----MEASURES----#
##################

#{
  measure: count_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
  }

  measure: sum_base_salary_fact {
    type: sum
    sql: ${base_salary_fact} ;;
  }

  measure: sum_base_salary_predict {
    type: sum
    sql: ${base_salary_predict} ;;
  }

  measure: sum_base_salary_predict_with_g2n {
    type: sum
    sql: ${base_salary_predict_with_g2n} ;;
  }

  measure: sum_gross_pay_fact {
    type: sum
    sql: ${gross_pay_fact} ;;
  }

  measure: sum_gross_pay_predict {
    type: sum
    sql: ${gross_pay_predict} ;;
  }

  measure: sum_gross_pay_predict_with_g2n {
    type: sum
    sql: ${gross_pay_predict_with_g2n} ;;
  }

  measure: sum_net_pay_fact {
    type: sum
    sql: ${net_pay_fact} ;;
  }

  measure: sum_net_pay_predict {
    type: sum
    sql: ${net_pay_predict} ;;
  }

  measure: sum_net_pay_predict_with_g2n {
    type: sum
    sql: ${net_pay_predict_with_g2n} ;;
  }

  measure: sum_liabilities_fact {
    type: sum
    sql: ${liabilities_fact} ;;
  }

  measure: sum_liabilities_predict {
    type: sum
    sql: ${liabilities_predict} ;;
  }

  measure: sum_liabilities_predict_with_g2n {
    type: sum
    sql: ${liabilities_predict_with_g2n} ;;
  }

#}

}

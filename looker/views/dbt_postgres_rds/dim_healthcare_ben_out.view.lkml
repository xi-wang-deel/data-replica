view: dim_healthcare_ben_out {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_healthcare_ben_out
    -- if prod -- analytics.dbt_postgres_rds.dim_healthcare_ben_out
    ;;

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
  }
  dimension: account_number_type {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER_TYPE" ;;
  }
  dimension: bank_code {
    type: string
    sql: ${TABLE}."BANK_CODE" ;;
  }
  dimension: bank_code_type {
    type: string
    sql: ${TABLE}."BANK_CODE_TYPE" ;;
  }
  dimension: bank_name {
    type: string
    sql: ${TABLE}."BANK_NAME" ;;
  }
  dimension_group: benefit_effective {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."BENEFIT_EFFECTIVE_DATE" ;;
  }
  dimension_group: birth {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."BIRTH_DATE" ;;
  }
  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }
  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }
  dimension: contract_currency {
    type: string
    sql: ${TABLE}."CONTRACT_CURRENCY" ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }
  dimension: employee_nationality {
    type: string
    sql: ${TABLE}."EMPLOYEE_NATIONALITY" ;;
  }
  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }
  dimension_group: eor_benefit_end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."EOR_BENEFIT_END_DATE" ;;
  }
  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }
  dimension: gender {
    type: string
    sql: ${TABLE}."GENDER" ;;
  }
  dimension: health_insurance {
    type: string
    sql: ${TABLE}."HEALTH_INSURANCE" ;;
  }
  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }
  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }
  dimension: life_insurance {
    type: string
    sql: ${TABLE}."LIFE_INSURANCE" ;;
  }
  dimension: middle_name {
    type: string
    sql: ${TABLE}."MIDDLE_NAME" ;;
  }
  dimension: national_insurance_number_ben {
    type: string
    sql: ${TABLE}."NATIONAL_INSURANCE_NUMBER_BEN" ;;
  }
  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
  }
  dimension: salary {
    type: number
    sql: ${TABLE}."SALARY" ;;
  }
  dimension_group: salary_effective {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SALARY_EFFECTIVE_DATE" ;;
  }
  dimension_group: start_end_date_updated {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_END_DATE_UPDATED_DATE" ;;
  }
  dimension: street {
    type: string
    sql: ${TABLE}."STREET" ;;
  }
  dimension: zip {
    type: zipcode
    sql: ${TABLE}."ZIP" ;;
  }
  dimension: plan_type {
    type: string
    sql:
      case
        when ${life_insurance} is not null and ${health_insurance} is not null then concat(ifnull(${life_insurance},''), ' ; ', ifnull(${health_insurance},''))
        when ${life_insurance} is null and ${health_insurance} is not null then ${health_insurance}
        when ${life_insurance} is not null and ${health_insurance} is null then ${life_insurance}
        else null
      end;;
  }
  measure: count {
    type: count
    drill_fields: [middle_name, first_name, bank_name, last_name, company_name]
  }
}

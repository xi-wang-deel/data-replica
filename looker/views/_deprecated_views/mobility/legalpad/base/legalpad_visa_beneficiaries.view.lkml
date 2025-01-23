view: legalpad_visa_beneficiaries {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.legalpad_visa_beneficiaries
        -- if prod -- analytics.dbt_mobility.legalpad_visa_beneficiaries
    ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension_group: beneficiary_created {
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
    sql: ${TABLE}."BENEFICIARY_CREATED_DATE" ;;
  }

  dimension: beneficiary_email {
    type: string
    sql: ${TABLE}."BENEFICIARY_EMAIL" ;;
  }

  dimension: beneficiary_id {
    type: string
    sql: ${TABLE}."BENEFICIARY_ID" ;;
  }

  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_NAME" ;;
  }

  dimension: billing_city {
    type: string
    sql: ${TABLE}."BILLING_CITY" ;;
  }

  dimension: billing_country {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY" ;;
  }

  dimension: billing_state {
    type: string
    sql: ${TABLE}."BILLING_STATE" ;;
  }

  dimension: contact_id {
    type: string
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: mailing_city {
    type: string
    sql: ${TABLE}."MAILING_CITY" ;;
  }

  dimension: mailing_country {
    type: string
    sql: ${TABLE}."MAILING_COUNTRY" ;;
  }

  dimension: mailing_state {
    type: string
    sql: ${TABLE}."MAILING_STATE" ;;
  }

  dimension: mailing_street {
    type: string
    sql: ${TABLE}."MAILING_STREET" ;;
  }

  dimension: phone {
    type: string
    sql: ${TABLE}."PHONE" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  measure: count {
    type: count
    drill_fields: [account_name, beneficiary_name, first_name, last_name]
  }
}

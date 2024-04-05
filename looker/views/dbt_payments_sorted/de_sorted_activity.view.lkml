view: de_sorted_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sorted_public.de_sorted_activity
    -- if prod -- analytics.dbt_sorted_public.de_sorted_activity
    ;;

  dimension_group: contract_created_at {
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
    sql: CAST(${TABLE}."CONTRACT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_month_last_day_or_now {
    description: "Use this flag when grouping by month"
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: id_contract_created {
    type: number
    sql: ${TABLE}."ID_CONTRACT_CREATED" ;;
  }

  dimension: ic_de_contracts_created_in_past_90_days {
    type: number
    sql: ${TABLE}."IC_DE_CONTRACTS_CREATED_IN_PAST_90_DAYS" ;;
  }

  dimension: id_tax_registration_created {
    type: string
    sql: ${TABLE}."ID_TAX_REGISTRATION_CREATED" ;;
  }

  dimension: de_forms_created_in_past_90_days {
    type: number
    sql: ${TABLE}."DE_FORMS_CREATED_IN_PAST_90_DAYS" ;;
  }

  dimension: id_tax_registration_submitted {
    type: string
    sql: ${TABLE}."ID_TAX_REGISTRATION_SUBMITTED" ;;
  }

  dimension: de_forms_submitted_in_past_90_days {
    type: number
    sql: ${TABLE}."DE_FORMS_SUBMITTED_IN_PAST_90_DAYS" ;;
  }

  dimension_group: tax_registration_created_at {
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
    sql: CAST(${TABLE}."TAX_REGISTRATION_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: tax_registration_submitted_at {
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
    sql: CAST(${TABLE}."TAX_REGISTRATION_SUBMITTED_AT" AS TIMESTAMP_NTZ) ;;
  }

#### MEASURES ####

  measure: count_ic_de_contracts_created_in_past_90_days {
    label: "# Contracts Created In Past 90 Days (Rolling)"
    type: average
    sql: ${TABLE}."IC_DE_CONTRACTS_CREATED_IN_PAST_90_DAYS" ;;
  }

  measure: count_de_forms_created_in_past_90_days {
    label: "# Tax Registrations Created In Past 90 Days (Rolling)"
    type: average
    sql: ${TABLE}."DE_FORMS_CREATED_IN_PAST_90_DAYS" ;;
  }

  measure: count_de_forms_submitted_in_past_90_days {
    label: "# Tax Registrations Submitted In Past 90 Days (Rolling)"
    type: average
    sql: ${TABLE}."DE_FORMS_SUBMITTED_IN_PAST_90_DAYS" ;;
  }

}

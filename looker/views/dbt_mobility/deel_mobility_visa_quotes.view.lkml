view: deel_mobility_visa_quotes {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_visa_quotes
        -- if prod -- analytics.dbt_mobility.deel_mobility_visa_quotes
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
    label: "Visa Quote ID"
  }

  dimension: assessment_id {
    type: string
    sql: ${TABLE}."ASSESSMENT_ID" ;;
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: applicant_profile_id {
    type: number
    sql: ${TABLE}."APPLICANT_PROFILE_ID" ;;
  }

  dimension: visa_type_id {
    type: string
    sql: ${TABLE}."VISA_TYPE_ID" ;;
  }

  dimension_group: acceptance {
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
    sql: ${TABLE}."ACCEPTANCE_DATE" ;;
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

  dimension_group: invoice_processed {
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
    sql: ${TABLE}."INVOICE_PROCESSED_AT" ;;
  }

  dimension: applicant_nationality {
    type: string
    sql: ${TABLE}."APPLICANT_NATIONALITY" ;;
  }

  dimension: applicant_residence_country {
    type: string
    sql: ${TABLE}."APPLICANT_RESIDENCE_COUNTRY" ;;
  }

  dimension: dependent_cost_currency {
    type: string
    sql: ${TABLE}."DEPENDENT_COST_CURRENCY" ;;
  }

  dimension: applicant_cost_currency {
    type: string
    sql: ${TABLE}."APPLICANT_COST_CURRENCY" ;;
  }

  dimension: estimated_weeks_to_completion {
    type: string
    sql: ${TABLE}."ESTIMATED_WEEKS_TO_COMPLETION" ;;
  }

  dimension: quote_rejection_reason {
    type: string
    sql: ${TABLE}."QUOTE_REJECTION_REASON" ;;
  }

  dimension: quote_status {
    type: string
    sql: ${TABLE}."QUOTE_STATUS" ;;
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}."VISA_TYPE" ;;
  }

  dimension: visa_type_country {
    type: string
    sql: ${TABLE}."VISA_TYPE_COUNTRY" ;;
  }

  dimension: applicant_cost_amount {
    type: number
    sql: ${TABLE}."APPLICANT_COST_AMOUNT" ;;
  }

  dimension: dependent_cost_amount {
    type: number
    sql: ${TABLE}."DEPENDENT_COST_AMOUNT" ;;
  }

  dimension: dependents_quantity {
    type: number
    sql: ${TABLE}."DEPENDENTS_QUANTITY" ;;
  }

  dimension: hours_to_accept {
    type: number
    sql: datediff(hour,${created_date}, ${acceptance_date}) ;;
    value_format: "0.##"
    description: "Hours between quote created date and quote acceptance date"
  }

############### MEASURES ###############

  measure: count {
    type: count
    drill_fields: [quote_drill*]
  }

  measure: avg_hours_to_accept {
    type: average
    sql: ${hours_to_accept}  ;;
    drill_fields: [quote_drill*]
    value_format: "0.##"
    description: "Average hours between quote created date and quote acceptance date"
  }

 ############### SETS ###############

set: quote_drill {
  fields: [id, visa_type, visa_type_country, quote_status, hours_to_accept]
}

}

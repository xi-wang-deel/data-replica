view: fact_payment_methods {
  sql_table_name:
    -- if dev -- dev_analytics.payments.fact_payment_methods
    -- if prod -- analytics.payments.fact_payment_methods
    ;;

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

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: is_default {
    type: yesno
    sql: ${TABLE}."IS_DEFAULT" ;;
  }

  dimension: is_cross_border {
    type: yesno
    sql: ${TABLE}."IS_CROSS_BORDER" ;;
  }

  dimension: method_id {
    type: number
    sql: ${TABLE}."METHOD_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: issuer_country_code {
    type: string
    description: "Payment method issuer country code (e.g. AU, ES, US)"
    sql: ${TABLE}.issuer_country_code ;;
  }

  dimension: issuer_currency {
    type: string
    description: "Payment method issuer currency"
    sql: ${TABLE}.issuer_currency ;;
  }

  dimension: card_brand {
    type: string
    description: "Card brand (e.g. visa, mastercard)"
    sql: ${TABLE}.card_brand ;;
  }

  dimension: card_funding_type {
    type: string
    description: "Type of card funding: credit, debit, or prepaid"
    sql: ${TABLE}.card_funding_type ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension_group: refreshed {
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
    sql: ${TABLE}."REFRESHED_AT" ;;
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

  dimension: verification_status {
    type: string
    sql: ${TABLE}."VERIFICATION_STATUS" ;;
  }

  dimension: verify_attempts {
    type: number
    sql: ${TABLE}."VERIFY_ATTEMPTS" ;;
  }

  measure: count {
    type: count
    drill_fields: [profile_id]
  }
}

view: dim_revenue_stream {
  sql_table_name:
    -- if dev -- dev_analytics.revenue.dim_revenue_stream
    -- if prod -- analytics.revenue.dim_revenue_stream
    ;;


  dimension: revenue_stream_id {
    primary_key: yes
    type: number
    hidden: yes
    sql: ${TABLE}."REVENUE_STREAM_ID" ;;
  }

  dimension: revenue_stream_code {
    type: string
    sql: ${TABLE}."REVENUE_STREAM_CODE" ;;
  }

  dimension: revenue_type {
    type: string
    sql: ${TABLE}."REVENUE_TYPE" ;;
  }

  dimension: revenue_category {
    type: string
    sql: ${TABLE}."REVENUE_CATEGORY" ;;
  }

  dimension: bod_revenue_category {
    type: string
    sql: ${TABLE}."BOD_REVENUE_CATEGORY" ;;
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  dimension: active {
    type: number
    sql: ${TABLE}."ACTIVE" ;;
  }

  dimension: is_mrr {
    type: yesno
    sql: ${TABLE}."IS_MRR" ;;
  }

  dimension: is_arr {
    type: yesno
    sql: ${TABLE}."IS_ARR" ;;
  }

  dimension: is_recurring {
    type: yesno
    sql: ${TABLE}."IS_RECURRING" ;;
    description: "Yes/No field identifying revenue streams that are considered recurring for ARR calculations."
  }

  dimension: is_saas {
    type: yesno
    sql: ${TABLE}."IS_SAAS" ;;
  }

  dimension: is_manual {
    type: yesno
    sql: ${TABLE}."IS_MANUAL" ;;
    description: "Yes if the stream's revenue is manually inserted into our revenue table, usually after the month is over."
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
    description: "Describes what the revenue stream is and how it functions."
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
    description: "Specific revenue streams have a standardized primary product code used for GTM reporting."
  }

  dimension: business_unit {
    type: string
    sql:${TABLE}."BUSINESS_UNIT" ;;
    case_sensitive: no
  }

  dimension: new_revenue_type {
    type: string
    sql:${TABLE}."NEW_REVENUE_TYPE" ;;
  }

  dimension: new_revenue_stream {
    type: string
    sql: ${TABLE}."NEW_REVENUE_STREAM" ;;
  }

  dimension: revenue_stream_type {
    type: string
    sql: case when ${revenue_stream} IN ('deelShield','dpaAgreement','equipment','advanceFee','earlyPayout','fxAdvanceFee','deelCardsDeliveryFee','deelCardsInterchange','deelCardsNewCardFee','fxDeelCards','fxDeelCardSpend','deelPremium','roots') then 'extra' else 'core' end;;
  }

  dimension: recognition_date_source {
    type: string
    sql: ${TABLE}."RECOGNITION_DATE_SOURCE" ;;
    description: "The source field used for determining Revenue Date."
  }

  dimension: governing_company {
    type: string
    sql: ${TABLE}."GOVERNING_COMPANY" ;;
    description: "The internal company (Deel, PayGroup, or PaySpace) that manages this revenue stream."
  }

  measure: count {
    type: count_distinct
    sql: ${revenue_stream} ;;
    drill_fields: []
  }
}

view: fact_mobility_subscriptions {
    sql_table_name:
    -- if dev -- dev_analytics.mobility.fact_mobility_subscriptions
    -- if prod -- analytics.mobility.fact_mobility_subscriptions
    ;;

  dimension: subscription_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."SUBSCRIPTION_ID" ;;
    label: "Subscription ID"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: management_fee_local_currency {
    type: string
    sql: ${TABLE}."MANAGEMENT_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: has_visa_management_fee_discount {
    type: yesno
    sql: ${TABLE}."HAS_VISA_MANAGEMENT_FEE_DISCOUNT" ;;
  }

  dimension: management_fee_amount {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE_AMOUNT" ;;
  }

  dimension: management_fee_amount_usd {
    type: number
    sql: ${TABLE}."MANAGEMENT_FEE_AMOUNT_USD" ;;
  }

  dimension: quote_creation_agent {
    type: string
    sql: ${TABLE}."QUOTE_CREATION_AGENT" ;;
    description: "Agent that created the last quote attached to the subscription contract"
  }

  dimension_group: first_vmf {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_VMF_DATE" ;;
  }

#### MEASURES ####

  measure: count {
    type: count
  }

  measure: total_management_fee_usd {
    type: sum
    sql: ${management_fee_amount_usd} ;;
    description: "Total Subscription Fee in USD"
  }

  measure: total_management_fee {
    type: sum
    sql: ${management_fee_amount} ;;
    description: "Total Subscription Fee in Local Currency"
  }
}

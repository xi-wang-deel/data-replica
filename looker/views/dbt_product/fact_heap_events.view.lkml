view: fact_heap_events {
  sql_table_name: "DBT_PRODUCT"."FACT_HEAP_EVENTS"
    ;;

  dimension_group: event_timestamp {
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
    sql: ${TABLE}."EVENT_TIMESTAMP" ;;
  }

  dimension: global_parameter_account {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_ACCOUNT" ;;
  }

  dimension: global_parameter_deel_internal {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_DEEL_INTERNAL" ;;
  }

  dimension: global_parameter_profile_id {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_PROFILE_ID" ;;
  }

  dimension: heap_event_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."HEAP_EVENT_ID" ;;
  }

  dimension: heap_user_id {
    type: number
    sql: ${TABLE}."HEAP_USER_ID" ;;
  }

  dimension: parameter_ab_coverage_picker {
    type: number
    sql: ${TABLE}."PARAMETER_AB_COVERAGE_PICKER" ;;
  }

  dimension: parameter_ab_premium_pricing {
    type: number
    sql: ${TABLE}."PARAMETER_AB_PREMIUM_PRICING" ;;
  }

  dimension_group: heap_join_date {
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
    sql: ${TABLE}."HEAP_JOIN_DATE" ;;
  }

  dimension: parameter_contract_id {
    type: string
    sql: ${TABLE}."PARAMETER_CONTRACT_ID" ;;
  }

  dimension: parameter_contract_oid {
    type: string
    sql: ${TABLE}."PARAMETER_CONTRACT_OID" ;;
  }

  dimension: parameter_contract_type {
    type: string
    sql: ${TABLE}."PARAMETER_CONTRACT_TYPE" ;;
  }

  dimension: parameter_event_action {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_ACTION" ;;
  }

  dimension: parameter_event_area {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_AREA" ;;
  }

  dimension: parameter_event_category {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_CATEGORY" ;;
  }

  dimension: parameter_event_product {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_PRODUCT" ;;
  }

  dimension: parameter_organization_id {
    type: string
    sql: ${TABLE}."PARAMETER_ORGANIZATION_ID" ;;
  }

  dimension: parameter_selected_coverage {
    type: string
    sql: ${TABLE}."PARAMETER_SELECTED_COVERAGE" ;;
  }

  dimension: parameter_proposed_offer {
    type: string
    sql: ${TABLE}."PARAMETER_PROPOSED_OFFER" ;;
  }

  dimension: parameter_contract_country {
    type: string
    sql: ${TABLE}."PARAMETER_CONTRACT_COUNTRY" ;;
  }

  dimension: parameter_selected_coverage_price {
    type: number
    sql: ${TABLE}."PARAMETER_SELECTED_COVERAGE_PRICE" ;;
  }

  dimension: parameter_type_of_worker {
    type: string
    sql: ${TABLE}."PARAMETER_TYPE_OF_WORKER" ;;
  }

  dimension: parameter_work_email {
    type: string
    sql: ${TABLE}."PARAMETER_WORK_EMAIL" ;;
  }

    dimension: global_parameter_env {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_ENV" ;;
  }

    dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }

  dimension_group: return_after_user_created {
    type: duration
    sql_start: ${heap_join_date_raw} ;;
    sql_end: ${event_timestamp_raw} ;;
  }

############
# MEASURES #
############

  measure: count_distinct_events {
    type: count_distinct
    sql: ${heap_event_id} ;;
  }

  measure: count_distinct_users {
    type: count_distinct
    sql: ${heap_user_id} ;;
  }


############
# PARMATERS #
############

parameter: date_granularity {
  type: unquoted
  allowed_value: {
    label: "Day"
    value: "day"
  }
  allowed_value: {
    label: "Week"
    value: "week"
  }
}

#################
# DYNAMIC FIELDS #
#################

  dimension: event_timestamp_dynamic {
    sql:
    {% if date_granularity._parameter_value == 'day' %}
      ${event_timestamp_date}
    {% elsif date_granularity._parameter_value == 'week' %}
      ${event_timestamp_week}
    {% else %}
      ${event_timestamp_week}
    {% endif %};;
  }
}

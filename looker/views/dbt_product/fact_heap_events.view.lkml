view: fact_heap_events {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_heap_events
    -- if prod -- analytics.dbt_product.fact_heap_events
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
    group_label: "AB Coverage Picker"
    type: number
    sql: ${TABLE}."PARAMETER_AB_COVERAGE_PICKER" ;;
  }

  dimension: parameter_ab_premium_pricing {
    group_label: "AB Premium Pricing"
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

  dimension: heap_ip {
    type: string
    sql: ${TABLE}."HEAP_IP" ;;
  }

  dimension: heap_city {
    type: string
    sql: ${TABLE}."HEAP_CITY" ;;
  }

  dimension: heap_country {
    type: string
    sql: ${TABLE}."HEAP_COUNTRY" ;;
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

################
# DERIVED TABLE #
################

### added as a check for the AB Premium Pricing
view: ip_ct {
  view_label: "Fact Heap Events"
  derived_table: {
    sql:
      select
          heap_user_id,
          count(distinct heap_ip) ip_ct,
          count(distinct heap_city) city_ct,
          count(distinct heap_country) country_ct
      from "DBT_PRODUCT"."FACT_HEAP_EVENTS"
      -- date since start of experiment
      where date(event_timestamp) > '2023-06-23'

      -- proxy to estimate when user gets assigned to a bucket
      and (parameter_event_action = 'Work Email Completed'
      or (parameter_event_product = 'Variable Compensation'
          and parameter_event_action = 'Visualize Card'))
      group by 1 ;;
  }

  dimension: heap_user_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.heap_user_id ;;
  }

  dimension: ip_ct {
    group_label: "AB Premium Pricing"
    label: "# IPs / user account"
    type: number
    sql: ${TABLE}.ip_ct ;;
  }

  dimension: city_ct {
    group_label: "AB Premium Pricing"
    label: "# Cities / user account"
    type: number
    sql: ${TABLE}.city_ct ;;
  }

  dimension: country_ct {
    group_label: "AB Premium Pricing"
    label: "# Countries / user account"
    type: number
    sql: ${TABLE}.country_ct ;;
  }
}

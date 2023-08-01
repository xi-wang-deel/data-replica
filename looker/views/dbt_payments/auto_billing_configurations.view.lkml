view: auto_billing_configurations {
  sql_table_name: "DBT_PAYMENTS"."AUTO_BILLING_CONFIGURATIONS" ;;
  drill_fields: [auto_billing_configuration_id]

  dimension: auto_billing_configuration_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."AUTO_BILLING_CONFIGURATION_ID" ;;
  }
  dimension: billing_schedule_day_of_month {
    type: number
    sql: ${TABLE}."BILLING_SCHEDULE_DAY_OF_MONTH" ;;
  }
  dimension: billing_schedule_day_of_week {
    type: number
    sql: ${TABLE}."BILLING_SCHEDULE_DAY_OF_WEEK" ;;
  }
  dimension: billing_schedule_frequency {
    type: string
    sql: ${TABLE}."BILLING_SCHEDULE_FREQUENCY" ;;
  }
  dimension: billing_schedule_type {
    type: string
    sql: ${TABLE}."BILLING_SCHEDULE_TYPE" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension_group: deleted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DELETED_AT" ;;
  }
  dimension: emails {
    type: string
    sql: ${TABLE}."EMAILS" ;;
  }
  dimension: include_contract_types {
    type: string
    sql: ${TABLE}."INCLUDE_CONTRACT_TYPES" ;;
  }
  dimension: include_currencies {
    type: string
    sql: ${TABLE}."INCLUDE_CURRENCIES" ;;
  }
  dimension: include_group_id {
    type: number
    sql: ${TABLE}."INCLUDE_GROUP_ID" ;;
  }
  dimension: include_group_type {
    type: string
    sql: ${TABLE}."INCLUDE_GROUP_TYPE" ;;
  }
  dimension: include_legal_entities {
    type: string
    sql: ${TABLE}."INCLUDE_LEGAL_ENTITIES" ;;
  }
  dimension: local_collection_country {
    type: string
    sql: ${TABLE}."LOCAL_COLLECTION_COUNTRY" ;;
  }
  dimension: notification_type {
    type: string
    sql: ${TABLE}."NOTIFICATION_TYPE" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: payment_method_id {
    type: number
    sql: ${TABLE}."PAYMENT_METHOD_ID" ;;
  }
  dimension: public_id {
    type: string
    sql: ${TABLE}."PUBLIC_ID" ;;
  }
  dimension: sender_legal_entity_id {
    type: string
    sql: ${TABLE}."SENDER_LEGAL_ENTITY_ID" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      created_time,
      organization_id,
      notification_type,
      include_contract_types,
      include_group_type,
      auto_billing_configuration_id,
      billing_schedule_frequency
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [auto_billing_configuration_id]
  }
}

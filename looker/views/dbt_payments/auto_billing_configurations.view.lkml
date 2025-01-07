view: auto_billing_configurations {
    sql_table_name:
        -- if dev -- dev_analytics.payments.auto_billing_configurations
        -- if prod -- analytics.payments.auto_billing_configurations
    ;;

  drill_fields: [auto_billing_configuration_id]

  dimension: auto_billing_configuration_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."AUTO_BILLING_CONFIGURATION_ID" ;;
    description: "Primary key."
  }

  dimension: billing_schedule_day_of_month {
    type: number
    sql: ${TABLE}."BILLING_SCHEDULE_DAY_OF_MONTH" ;;
    description: "Day of the month of the billing schedule"
  }

  dimension: billing_schedule_day_of_week {
    type: number
    sql: ${TABLE}."BILLING_SCHEDULE_DAY_OF_WEEK" ;;
    description: "Day of the week of the billing schedule"
  }

  dimension: billing_schedule_frequency {
    type: string
    sql: ${TABLE}."BILLING_SCHEDULE_FREQUENCY" ;;
    description: "Schedule frequency of billing"
  }

  dimension: billing_schedule_type {
    type: string
    sql: ${TABLE}."BILLING_SCHEDULE_TYPE" ;;
    description: "Type of the auto billing schedule"
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
    description: "When the auto billing configuration was created"
  }

  dimension_group: deleted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DELETED_AT" ;;
    description: "When the auto billing configuration was (soft) deleted"
  }

  dimension: emails {
    type: string
    sql: ${TABLE}."EMAILS" ;;
    description: "List of email addresses to send an email if the notification type is EMAIL"
  }

  dimension: include_contract_types {
    type: string
    sql: ${TABLE}."INCLUDE_CONTRACT_TYPES" ;;
    description: "Allows to filter invoices by contract type"
  }

  dimension: include_currencies {
    type: string
    sql: ${TABLE}."INCLUDE_CURRENCIES" ;;
    description: "Currencies of the invoices to be filtered"
  }

  dimension: include_group_id {
    type: number
    sql: ${TABLE}."INCLUDE_GROUP_ID" ;;
    description: "ID of the group to filter by"
  }

  dimension: include_group_type {
    type: string
    sql: ${TABLE}."INCLUDE_GROUP_TYPE" ;;
    description: "Allows to select how to filter the invoices to bill"
  }

  dimension: include_legal_entities {
    type: string
    sql: ${TABLE}."INCLUDE_LEGAL_ENTITIES" ;;
    description: "List of legal entities to select invoices from"
  }

  dimension: local_collection_country {
    type: string
    sql: ${TABLE}."LOCAL_COLLECTION_COUNTRY" ;;
    description: "Indicates the country related to the local collection meaning a custom sender legal entity is used and the payment statement needs VAT added"
  }

  dimension: notification_type {
    type: string
    sql: ${TABLE}."NOTIFICATION_TYPE" ;;
    description: "Used to define which way to notify the client or csm with"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Organization ID for the auto billing configuration"
  }

  dimension: payment_method_id {
    type: number
    sql: ${TABLE}."PAYMENT_METHOD_ID" ;;
    description: "ID of the payment method attached to the auto billing configuration"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}."PUBLIC_ID" ;;
    description: "System public ID"
  }

  dimension: sender_legal_entity_id {
    type: number
    sql: ${TABLE}."SENDER_LEGAL_ENTITY_ID" ;;
    description: "Custom sender legal entity, used if bill needs to send the statements from a different legal entity, by default NULL sender legal entity will pick the Deel US entity"
  }

  dimension: recipient_legal_entity_id {
    type: number
    sql: ${TABLE}."RECIPIENT_LEGAL_ENTITY_ID" ;;
    description: "Custom recipient legal entity, filled only if include_legal_entities field has one value"
  }

  dimension: is_paygroup {
    type: yesno
    sql: ${TABLE}."IS_PAY_GROUP" ;;
    description: "True if entity is Paygroup entity"
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
    description: "When the auto billing configuration was last updated"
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
    description: "Count of auto billing configurations"
  }

  measure: count_unique_organizations {
    type: count_distinct
    sql:  ${organization_id} ;;
    drill_fields: [organization_id]
    description: "Count of unique organizations"
  }
}

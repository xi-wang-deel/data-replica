view: auto_billing_configurations {
  sql_table_name:
   -- if dev -- dev_analytics.payments.auto_billing_configurations
   -- if prod -- analytics.payments.auto_billing_configurations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 03/20/25
## Updated date: 03/20/25
## Description: This view is for surfacing the auto billing configuration data in the Analytics database. This dataset is used to power the Looker Auto Billing Configurations explore.

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: auto_billing_configuration_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.auto_billing_configuration_id ;;
    description: "Primary key for the auto billing configuration"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to Organizations table"
  }

  dimension: recipient_legal_entity_id {
    type: number
    sql: ${TABLE}.recipient_legal_entity_id ;;
    description: "Custom recipient legal entity, filled only if include_legal_entities field has one value"
  }

  dimension: payment_method_id {
    type: number
    sql: ${TABLE}.payment_method_id ;;
    description: "Reference to payment method table"
  }

  dimension: include_group_id {
    type: number
    sql: ${TABLE}.include_group_id ;;
    description: "Id of the group to filter by"
  }

  dimension: sender_legal_entity_id {
    type: string
    sql: ${TABLE}.sender_legal_entity_id ;;
    description: "Custom sender legal entity, used if bill needs to send the statements from a different legal entity, by default NULL sender legal entity will pick the Deel US entity"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "ProfileId to use to generate the statements"
  }

  dimension: attach_payment_statement_to_email_consented_by_profile_id {
    type: number
    sql: ${TABLE}.attach_payment_statement_to_email_consented_by_profile_id ;;
    description: "ProfileId of user who consented to attach payment statement to email"
  }

  dimension: notification_type {
    type: string
    sql: ${TABLE}.notification_type ;;
    description: "Used to define which way to notify the client or csm with"
  }

  dimension: local_collection_country {
    type: string
    sql: ${TABLE}.local_collection_country ;;
    description: "Indicates the country related to the local collection meaning a custom sender legal entity is used and the payment statement needs VAT added"
  }

  dimension: include_group_type {
    type: string
    sql: ${TABLE}.include_group_type ;;
    description: "Allows to select how to filter the invoices to bill"
  }

  dimension: emails {
    type: string
    sql: ${TABLE}.emails ;;
    description: "List of email addresses to send an email if the notification type is EMAIL"
  }

  dimension: include_contract_types {
    type: string
    sql: ${TABLE}.include_contract_types ;;
    description: "Allows to filter invoices by contract type"
  }

  dimension: include_currencies {
    type: string
    sql: ${TABLE}.include_currencies ;;
    description: "Currencies of the invoices to be filtered"
  }

  dimension: include_invoice_types {
    type: string
    sql: ${TABLE}.include_invoice_types ;;
    description: "Allows to filter invoices by invoice type"
  }

  dimension: billing_schedule_frequency {
    type: string
    sql: ${TABLE}.billing_schedule_frequency ;;
    description: "Billing schedule frequency"
  }

  dimension: billing_schedule_type {
    type: string
    sql: ${TABLE}.billing_schedule_type ;;
    description: "Billing schedule specific type"
  }

  dimension: attachment_payment_statement_type {
    type: string
    sql: ${TABLE}.attachment_payment_statement_type ;;
    description: "Type of payment statement to be attached to email"
  }

  dimension: product_types {
    type: string
    sql: ${TABLE}.product_types ;;
    description: "Product types to include in the auto billing"
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "Type of payment method"
  }

  dimension: payment_method_type {
    type: string
    sql: ${TABLE}.payment_method_type ;;
    description: "Type of payment method, encapsulated between push and pull"
  }

  dimension: billing_schedule_day_of_month {
    type: number
    sql: ${TABLE}.billing_schedule_day_of_month ;;
    description: "Day of month the autobilling configuration is set up"
  }

  dimension: billing_schedule_day_of_week {
    type: number
    sql: ${TABLE}.billing_schedule_day_of_week ;;
    description: "Day of week the autobilling configuration is set up"
  }

  dimension: include_legal_entities {
    type: string
    sql: ${TABLE}.include_legal_entities ;;
    description: "List of legal entities to select invoices from"
  }

  dimension: is_paygroup {
    type: yesno
    sql: ${TABLE}.is_pay_group ;;
    description: "If this configuration is for PayGroup"
  }

  dimension: attach_invoice_to_email {
    type: yesno
    sql: ${TABLE}.attach_invoice_to_email ;;
    description: "If invoice should be attached to email"
  }

  dimension: should_initiate_payment {
    type: yesno
    sql: ${TABLE}.should_initiate_payment ;;
    description: "Flag to indicate if the payment statement should initiate the payment (status=processing) otherwise the status will be (awaiting_payment)"
  }

  dimension: include_fees {
    type: yesno
    sql: ${TABLE}.include_fees ;;
    description: "If the deel fees should be included in the payment statement, however this can be set only in one configuration per organization."
  }

  dimension: use_client_balance {
    type: yesno
    sql: ${TABLE}.use_client_balance ;;
    description: "Flag to indicate if the client balance should be used to pay the statement."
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the config was created"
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the config was updated"
  }

  dimension_group: deleted {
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
    sql: ${TABLE}.deleted_at ;;
    description: "Timestamp when the config was deleted"
  }

  dimension_group: attach_payment_statement_to_email_consented {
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
    sql: ${TABLE}.attach_payment_statement_to_email_consented_at ;;
    description: "Timestamp when the user consented to attach payment statement to email"
  }

  dimension: custom_payment_instructions {
    type: string
    sql: ${TABLE}.custom_payment_instructions ;;
    description: "Custom payment instructions to use for the statements"
  }

#}

}

view: dim_payments_method {
    sql_table_name:
        -- if dev -- dev_analytics.payments.dim_payments_method
        -- if prod -- analytics.payments.dim_payments_method
    ;;

## Owner: Bohdan Karasov
## Created date: 2023-09-20
## Description: This view stores actual PSPs to perform the actual money movement out of deel - given country, currency and the chosen method.

############
#---SETS---#
############

#{
  set: drill_details {
    fields: [
      payment_method_id,
      created_raw,
      profile_id,
      method_name,
      is_default,
      status,
      is_auto_withdraw_enabled
    ]
  }
#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: payment_method_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."PAYMENT_METHOD_ID" ;;
    description: "Primary key. It's currently referenced in `public.withdraw_method.payload->>deel` column and `public.client_method.payload->>deel`"
  }
  dimension: payment_method_uuid {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD_UUID" ;;
    description: "UUID of the method"
  }
  dimension_group: archived {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ARCHIVED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: client_ref {
    type: string
    sql: ${TABLE}."CLIENT_REF" ;;
    description: "The client-side id of the entity the method belongs to. References different external resources depending on client_type"
  }
  dimension: client_type {
    type: string
    sql: ${TABLE}."CLIENT_TYPE" ;;
    description: "The client type. A (client_type, client_ref) pair represents a unique method owner"
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: deleted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: funds_distribution {
    type: number
    sql: ${TABLE}."FUNDS_DISTRIBUTION" ;;
    description: "Percentage of funds distribution between methods (bank accounts) of client/employee"
  }
  dimension: is_auto_withdraw_enabled {
    type: yesno
    sql: ${TABLE}."IS_AUTO_WITHDRAW_ENABLED" ;;
    description: "When true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds"
  }
  dimension: is_active_version {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE_VERSION" ;;
    description: "Represents if the method record contains the active version of method data among all method versions with same method_chain_id"
  }
  dimension: has_more_than_one_active_method {
    type: yesno
    sql: ${TABLE}."HAS_MORE_THAN_ONE_ACTIVE_METHOD" ;;
    description: "True if the number of active methods per profile > 1"
  }
  dimension: active_methods_count {
    type: number
    sql: ${TABLE}."ACTIVE_METHODS_COUNT" ;;
    description: "The number of distinct payment_method_chain_id per profile_id where is_active_version = true and archived_at is null"
  }
  dimension: is_default {
    type: yesno
    sql: ${TABLE}."IS_DEFAULT" ;;
    description: "Represents if the method is selected as preferred"
  }
  dimension: method_name {
    type: string
    sql: ${TABLE}."METHOD_NAME" ;;
    description: "Name for the method given by the user"
  }
  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
    description: "Registered as alpha2 country code."
  }
  dimension: address_country {
    type: string
    sql: ${TABLE}.address_country ;;
    description: "The country associated with the address for the payment method. This typically indicates the geographical location of the payment method's registered address."
  }
  dimension: bic {
    type: string
    sql: ${TABLE}.bic ;;
    description: "The Bank Identifier Code (BIC) or SWIFT code associated with the payment method. This is primarily used for identifying banks in international financial transactions."
  }
  dimension: profile_data_country {
    type: string
    sql: ${TABLE}.profile_data_country ;;
    description: "The country specified in the general profile data linked to this payment method. This could be the primary country of the profile holder associated with the payment method."
  }
  dimension: profile_data_invoice_country {
    type: string
    sql: ${TABLE}.profile_data_invoice_country ;;
    description: "The country specified in the profile data designated for invoicing purposes related to this payment method. This country may be used to determine tax or regional settings for invoices."
  }
  dimension: profile_data_tax_residence {
    type: string
    sql: ${TABLE}.profile_data_tax_residence ;;
    description: "The country of tax residence as indicated in the profile data associated with this payment method. This is important for tax reporting and compliance."
  }
  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
    description: "Id of profile to join on dim_profile view"
  }
  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
    description: "Represents the external PSP in which the method belongs. Details in the data column are formatted are stored against the specific payment provider specified"
  }
  dimension: payment_method {
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "Payment method (bank_transfer, alviere, pay_pal, etc.)"
  }
  dimension: provider_ref {
    type: string
    sql: ${TABLE}."PROVIDER_REF" ;;
    description: "For contractors, the provider ref is unique for the profile id, so there can't be multiple methods. For client methods, there can be multiple methods belonging to the same user with the same provider ref"
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Some providers will need to approve a new method before it can be used. For other providers the method will be created with the APPROVED status.
                  - NEW: The method has been newly created.
                  - PENDING: The payment provider has been called and the new method is waiting for callback approval.
                  - FAILED: The method creation was attempted and failed. This is a terminal state.
                  - APPROVED: The method creation has been attempted and was successful."
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
#}

##################
#--- MEASURES ---#
##################

#{
  measure: count_methods {
    type: count
    drill_fields: [drill_details*]
    description: "The number of payment_method_ids"
  }
  measure: count_active_methods {
    type: count_distinct
    sql: ${payment_method_id} ;;
    filters: [archived_date: "NULL"]
    drill_fields: [drill_details*]
    description: "The number of payment_method_ids where archived_at is empty"
  }
  measure: count_total_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [drill_details*]
    description: "The number of unique profile_ids"
  }
  measure: count_profiles_w_multiple_active_methods {
    type: count_distinct
    sql: ${profile_id} ;;
    filters: [active_methods_count: ">1"]
    drill_fields: [drill_details*]
    description: "The number of unique profile_ids with >1 active method"
  }
#}
}

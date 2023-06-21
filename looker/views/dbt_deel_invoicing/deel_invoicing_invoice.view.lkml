view: deel_invoicing_invoice {
  sql_table_name: "DBT_DEEL_INVOICING"."DEEL_INVOICING_INVOICE"
    ;;

  dimension: amount_due {
    type: number
    sql: ${TABLE}."AMOUNT_DUE" ;;
  }

  dimension: amount_remaining {
    type: number
    sql: ${TABLE}."AMOUNT_REMAINING" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension_group: due {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."DUE_DATE" ;;
  }

  dimension: filename {
    type: string
    sql: ${TABLE}."FILENAME" ;;
  }

  dimension: footer {
    type: string
    sql: ${TABLE}."FOOTER" ;;
  }

  dimension: invoice_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: invoice_number_override {
    type: string
    sql: ${TABLE}."INVOICE_NUMBER_OVERRIDE" ;;
  }

  dimension_group: issued {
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
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: issuer_billing_address {
    type: string
    sql: ${TABLE}."ISSUER_BILLING_ADDRESS" ;;
  }

  dimension: issuer_email {
    type: string
    sql: ${TABLE}."ISSUER_EMAIL" ;;
  }

  dimension: issuer_id {
    type: string
    sql: ${TABLE}."ISSUER_ID" ;;
  }

  dimension: issuer_name {
    type: string
    sql: ${TABLE}."ISSUER_NAME" ;;
  }

  dimension: issuer_phone {
    type: string
    sql: ${TABLE}."ISSUER_PHONE" ;;
  }

  dimension: issuer_tax_id {
    type: string
    sql: ${TABLE}."ISSUER_TAX_ID" ;;
  }

  dimension: issuer_vat_id {
    type: string
    sql: ${TABLE}."ISSUER_VAT_ID" ;;
  }

  dimension: language {
    type: string
    sql: ${TABLE}."LANGUAGE" ;;
  }

  dimension: paid {
    type: yesno
    sql: ${TABLE}."PAID" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: recipient_billing_address {
    type: string
    sql: ${TABLE}."RECIPIENT_BILLING_ADDRESS" ;;
  }

  dimension: recipient_name {
    type: string
    sql: ${TABLE}."RECIPIENT_NAME" ;;
  }

  dimension: recipient_tax_id {
    type: string
    sql: ${TABLE}."RECIPIENT_TAX_ID" ;;
  }

  dimension: sequencing_index {
    type: number
    sql: ${TABLE}."SEQUENCING_INDEX" ;;
  }

  dimension: sub_total {
    type: number
    sql: ${TABLE}."SUB_TOTAL" ;;
  }

  dimension: tax_amount {
    type: number
    sql: ${TABLE}."TAX_AMOUNT" ;;
  }

  dimension: total {
    type: number
    sql: ${TABLE}."TOTAL" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: use_case {
    type: string
    sql: ${TABLE}."USE_CASE" ;;
  }

  dimension_group: voided {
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
    sql: CAST(${TABLE}."VOIDED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: org_company_name {
    type: string
    sql: ${TABLE}."ORG_COMPANY_NAME" ;;
  }

  dimension: recipient_email {
    type: string
    sql: ${TABLE}."RECIPIENT_EMAIL" ;;
  }

  dimension: is_paid {
    type: yesno
    sql: ${TABLE}."IS_PAID" ;;
  }

  dimension: has_become_deel_client {
    type: yesno
    sql: ${TABLE}."HAS_BECOME_DEEL_CLIENT" ;;
  }

  dimension: has_become_sf_lead {
    type: yesno
    sql: ${TABLE}."HAS_BECOME_SF_LEAD" ;;
  }

  dimension: is_non_closed_sf_qualified_lead {
    type: yesno
    sql: ${TABLE}."IS_NON_CLOSED_SF_QUALIFIED_LEAD" ;;
  }

  dimension: has_marketing_interaction_but_not_deel_client {
    type: yesno
    sql: ${TABLE}."HAS_MARKETING_INTERACTION_BUT_NOT_DEEL_CLIENT" ;;
  }

  measure: count {
    label: "Count Distinct Invoices"
    type: count
    drill_fields: [invoice_id, created_raw, amount_due, due_raw]
  }

  measure: count_recipients {
    label: "Count Distinct Recipients"
    type: count_distinct
    sql: ${recipient_name} ;;
    drill_fields: [invoice_id, created_raw, issuer_name, sorted_auth_user.deel_profile_id, recipient_name]
  }

  measure: count_recipients_converted_deel_clients {
    label: "Count Distinct Recipients Converted to Deel Clients"
    description: "Count of external invoice recipients that have later on been converted to Deel clients. The conversion is inferred by checking that the date of reception of the invoice is prior to the date of creation of the Deel organization profile"
    type: count_distinct
    sql: ${recipient_name} ;;
    drill_fields: [invoice_id, created_raw, issuer_name, sorted_auth_user.deel_profile_id, recipient_name, dim_organization.organization_id, dim_organization.company_name]
    filters: [has_become_deel_client: "yes"]
  }

  measure: count_recipients_converted_sf_leads {
    label: "Count Distinct Recipients Converted Later to SF Leads"
    description: "Count of external invoice recipients that have later on been added to Salesforce. The conversion is inferred by checking that the date of reception of the invoice is prior to the date of creation of the Salesforce prospect"
    type: count_distinct
    sql: ${recipient_name} ;;
    drill_fields: [invoice_id, created_raw, issuer_name, sorted_auth_user.deel_profile_id, recipient_name, salesforce_prospects.company]
    filters: [has_become_sf_lead: "yes"]
  }

  measure: count_recipients_non_closed_sf_qualified_account {
    label: "Count Distinct Recipients That Are Non-Closed-Won SF Accounts"
    description: "Count of external invoice recipients that already exist in Salesforce as non-closed-won accounts. The pre-existence of the client in Salesforce is inferred by checking that the date of reception of the invoice is after the date of creation of the Salesforce account"
    type: count_distinct
    sql: ${recipient_name} ;;
    drill_fields: [invoice_id, created_raw, issuer_name, sorted_auth_user.deel_profile_id, recipient_name, salesforce_model.account_name]
    filters: [is_non_closed_sf_qualified_lead: "yes"]
  }


  measure: count_recipients_who_interacted_with_marketing_tools {
    label: "Count Distinct Recipients That Interacted With Marketing Tools After"
    description: "Count of external invoice recipients that interacted with the Deel marketing tools after receiving the invoice (but are not Deel clients yet). The post-interaction of the recipient with the Deel marketing tools is inferred by checking that the date of reception of the invoice is prior to the date of the creation of the inboud prospect in Salesforce"
    type: count_distinct
    sql: ${recipient_name} ;;
    drill_fields: [invoice_id, created_raw, issuer_name, sorted_auth_user.deel_profile_id, recipient_name, marketing_interaction.company]
    filters: [has_marketing_interaction_but_not_deel_client: "yes"]
  }
}

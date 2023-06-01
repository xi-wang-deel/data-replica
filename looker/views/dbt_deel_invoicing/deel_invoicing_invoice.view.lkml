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

  measure: count {
    label: "Count Distinct Invoices"
    type: count
    drill_fields: [invoice_id, created_raw, amount_due, due_raw]
  }

  measure: count_recipients {
    label: "Count Distinct Recipients"
    type: count_distinct
    sql: ${recipient_name} ;;
    drill_fields: [invoice_id, issued_raw, issuer_name, sorted_auth_user.deel_profile_id, recipient_name, recipient_billing_address, recipient_tax_id, dim_organization.organization_id, dim_organization.company_name, dim_organization.created_at_date]
  }
}

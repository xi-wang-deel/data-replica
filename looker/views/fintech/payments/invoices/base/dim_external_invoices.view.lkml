view: dim_external_invoices {
  sql_table_name:
   -- if dev -- dev_analytics.payments.dim_external_invoices
   -- if prod -- analytics.payments.dim_external_invoices
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'A table for external invoices. Brings together uploaded external invoices and generated pdf invoices. Note: all external invoices applicable to contractors.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "The invoice id"
  }

  dimension: invoice_number {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoice_number ;;
    description: "The invoice number"
  }

  dimension: business_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.business_id ;;
    description: "Foreign key linking the invoice to the corresponding business"
  }

  dimension: issuer_vat_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.issuer_vat_id ;;
    description: "The vat id of the issuer"
  }

  dimension: issuer_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.issuer_id ;;
    description: "The id of the issuer"
  }

  dimension: issuer_tax_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.issuer_tax_id ;;
    description: "The tax id of the issuer"
  }

  dimension: recipient_tax_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.recipient_tax_id ;;
    description: "The tax id of the recipient"
  }

  dimension: sequencing_index {
    type: number
    group_label: "Invoice Info"
    sql: ${TABLE}.sequencing_index ;;
    description: "The index of the invoice in the current year"
  }

  dimension: external_invoice_type {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.external_invoice_type ;;
    description: "We have 2 sources of external invoicing.

    Uploaded invoices - ('sorted_public', 'uploaded_invoices')
    Generated invoices - ('deel_invoicing', 'invoice')

    this will identify which source the invoice comes from"
  }

  dimension: attachment_filename {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.attachment_filename ;;
    description: "The name of the file uploaded by the user"
  }

  dimension: description {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.description ;;
    description: "The description of the invoice"
  }

  dimension: language {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.language ;;
    description: "Language of the invoice"
  }

  dimension: issuer_email {
    type: string
    group_label: "Issuer Info"
    sql: ${TABLE}.issuer_email ;;
    description: "The email of the issuer"
  }

  dimension: issuer_phone {
    type: string
    group_label: "Issuer Info"
    sql: ${TABLE}.issuer_phone ;;
    description: "The phone number of the issuer"
  }

  dimension: payment_method {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.payment_method ;;
    description: "Free field to describe the payment method of the invoice"
  }

  dimension: invoice_type {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.invoice_type ;;
    description: "The type of invoice"
  }

  dimension: recipient_billing_address {
    type: string
    group_label: "Recipient Info"
    sql: ${TABLE}.recipient_billing_address ;;
    description: "The billing address of the recipient: street, city, zip code, country"
  }

  dimension: issuer_name {
    type: string
    group_label: "Issuer Info"
    sql: ${TABLE}.issuer_name ;;
    description: "The name of the issuer"
  }

  dimension: use_case {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.use_case ;;
    description: "The use case"
  }

  dimension: filename {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.filename ;;
    description: "The filename of the invoice PDF"
  }

  dimension: recipient_name
  {
    type: string
    group_label: "Recipient Info"
    sql: ${TABLE}.recipient_name ;;
    description: "The name of the recipient"
  }

  dimension: org_company_name {
    type: string
    group_label: "Recipient Info"
    sql: ${TABLE}.org_company_name ;;
    description: "Name of the organization where the invoice is sent to"
  }

  dimension: recipient_email {
    type: string
    group_label: "Recipient Info"
    sql: ${TABLE}.recipient_email ;;
    description: "Email of the business where the invoice is sent to"
  }

  dimension: tax_rate {
    type: number
    group_label: "Invoice Info"
    sql: ${TABLE}.tax_rate ;;
    description: "The tax rate of the invoice"
  }

  dimension: currency {
    type: string
    group_label: "Invoice Info"
    sql: ${TABLE}.currency ;;
    description: "The currency that the amount fields are in"
  }

  dimension: tax_amount {
    type: number
    group_label: "Invoice Info"
    sql: ${TABLE}.tax_amount ;;
    description: "The total value of the taxes"
  }

  dimension: amount_remaining {
    type: number
    group_label: "Invoice Info"
    sql: ${TABLE}.amount_remaining ;;
    description: "The amount remaining to pay of the invoice"
  }

  dimension: total_amount {
    type: number
    group_label: "Invoice Info"
    sql: ${TABLE}.total_amount ;;
    description: "The total value of the invoice including taxes"
  }

  dimension: amount_due {
    type: number
    group_label: "Invoice Info"
    sql: ${TABLE}.amount_due ;;
    description: "The amount due of the invoice that won''t change"
  }

  dimension: sub_total {
    type: number
    group_label: "Invoice Info"
    sql: ${TABLE}.sub_total ;;
    description: "The sub total without tax of the invoice"
  }

  dimension: is_paid {
    type: yesno
    group_label: "Invoice Info"
    sql: ${TABLE}.is_paid ;;
    description: "is paid boolean"
  }

  dimension: has_become_deel_client {
    type: yesno
    group_label: "Recipient Info"
    sql: ${TABLE}.has_become_deel_client ;;
    description: "Boolean; external client that the invoice is sent to becomes a deel client"
  }

  dimension: has_become_sf_lead {
    type: yesno
    group_label: "Recipient Info"
    sql: ${TABLE}.has_become_sf_lead ;;
    description: "Boolean; external client that the invoice is sent to is a salesforce lead"
  }

  dimension: is_non_closed_sf_qualified_lead {
    type: yesno
    group_label: "Recipient Info"
    sql: ${TABLE}.is_non_closed_sf_qualified_lead ;;
    description: "Boolean; external client that the invoice is sent to is a non-closed salesforce qualified lead"
  }

  dimension: has_marketing_interaction_but_not_deel_client {
    type: yesno
    group_label: "Recipient Info"
    sql: ${TABLE}.has_marketing_interaction_but_not_deel_client ;;
    description: "Boolean; external client that the invoice is sent to has interacted with deel marketing tools after receiving the invoice (But Not a Deel Client yet)"
  }

  dimension_group: due_date {
    group_label: "Invoice Info"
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
    sql: ${TABLE}.due_date ;;
    description: "The due date of the invoice"
  }

  dimension_group: paid_at {
    group_label: "Invoice Info"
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
    sql: ${TABLE}.paid_at ;;
    description: "The date at which the invoice was paid"
  }

  dimension_group: created_at {
    group_label: "Invoice Info"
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
    description: "Timestamp of when the record was created"
  }

  dimension_group: updated_at {
    group_label: "Invoice Info"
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
    description: "Timestamp of when the record was last updated"
  }

  dimension_group: voided_at {
    group_label: "Invoice Info"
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
    sql: ${TABLE}.voided_at ;;
    description: "The date the invoice was voided"
  }

  dimension_group: issued_at {
    group_label: "Invoice Info"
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
    sql: ${TABLE}.issued_at ;;
    description: "The date the invoice was issued"
  }

  dimension: footer {
    group_label: "Invoice Info"
    type: string
    sql: ${TABLE}.footer ;;
    description: "Free field for the footer of the invoice"
  }

#}

}

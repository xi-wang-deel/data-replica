view: fact_deel_it_invoice_entries {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_invoice_entries
   -- if prod -- analytics.deel_it.fact_deel_it_invoice_entries
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan Sng' ;;
## Created date:10/23/24;;
## Updated date:09/06/2025;;
## Description:'Mart showing individual invoice entries, this is the child of the invoices table. For correct total invoice prices, taxes and such, please use the invoices table as it is not always correct to use the sum of the invoice entry fields. Here we can see what customers were buying and how much revenue we were recognising.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: billing_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.billing_entity_id ;;
    description: "UUID for the legal entity buying the contract"
  }

  dimension: contract_addon_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_addon_id ;;
    description: "Foreign Key for the contract addon if applicable"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "Foreign Key for the contract if applicable"
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "UUID for the hofy subsidiary that is making the sales"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Invoice Entry ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key"
  }

  dimension: invoice_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/invoicing/invoices/{{value}}/details](https://admin.app.hofy.com/invoicing/invoices/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.invoice_id ;;
    description: "Foreign key for the invoice of which this is a line item"
  }

  dimension: order_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/orders/{{value}}](https://admin.app.hofy.com/orders/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.order_id ;;
    description: "ID for the order which resulted in this line item, if applicable"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Customer organization making the purchase"
  }

  dimension: purchase_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.purchase_contract_id ;;
    description: "Foreign key for the purchase contract if applicable"
  }

  dimension: rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rental_contract_id ;;
    description: "Foreign key for the purchase contract if applicable"
  }

  dimension: repayment_plan_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.repayment_plan_id ;;
    description: "Foreign key to a payment plan"
  }

  dimension: billing_entity_address_state {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_address_state ;;
    description: "US state in which the legal entity being invoiced is based"
  }

  dimension: billing_entity_country_code {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_country_code ;;
    description: "Country code in which the legal entity being invoiced is based"
  }

  dimension: billing_entity_country_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_country_name ;;
    description: "Country name in which the legal entity being invoiced is based"
  }

  dimension: billing_entity_country_region {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_country_region ;;
    description: "Region in which the legal entity being invoiced is based"
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_name ;;
    description: "Name of the legal entity being invoiced"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.company_size_segment ;;
    description: "Banded size segment of the customer org 1-51, 50-200, 201-1000 etc"
  }

  dimension: end_user_address_state {
    type: string
    group_label: "User"
    sql: ${TABLE}.end_user_address_state ;;
    description: "US state of end user for the invoiced service / equipment"
  }

  dimension: end_user_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.end_user_country_code ;;
    description: "Country code of end user for the invoiced service / equipment"
  }

  dimension: end_user_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.end_user_country_name ;;
    description: "Country name of end user for the invoiced service / equipment"
  }

  dimension: end_user_country_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.end_user_country_region ;;
    description: "Region of end user for the invoiced service / equipment"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy subsidiary providing the service / equipment"
  }

  dimension: invoice_description {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.invoice_description ;;
    description: "Free text description of the invoice"
  }

  dimension: invoice_entry_type {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.invoice_entry_type ;;
    description: "The category of the invoice entry e.g. rental, purchase, service, warranty. These can be mapped to Deel revenue streams, see seed files."
  }

  dimension: invoice_reference {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.invoice_reference ;;
    description: "System generated description of the line item"
  }

  dimension: invoice_status {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.invoice_status ;;
    description: "Overall status of the invoice (paid, open, overdue ...)"
  }

  dimension: invoice_two_funding_status {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.invoice_two_funding_status ;;
    description: "If the invoice is TWO funded, what is the two status."
  }

  dimension: new_revenue_type {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.new_revenue_type ;;
    description: "Whether the invoice item is for new or recurring revenue. New revenue is that generated by organizations within their first 3 months on the platform."
  }

  dimension: organization_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization buying the services / equipment"
  }

  dimension: payment_method {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_method ;;
    description: "Method used to pay the invoice e.g. card, debit, bank_transfer"
  }

  dimension: payment_provider {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_provider ;;
    description: "Payment provider company used by the customer"
  }

  dimension: payment_schema {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_schema ;;
    description: "Payment schema for the invoiced service e.g. upfront, annual, monthly"
  }

  dimension: payment_session_type {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_session_type ;;
    description: "Stripe specific context and sparsely filled, not for use outside finance eng team"
  }

  dimension: price_currency {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.price_currency ;;
    description: "Currency for price amount"
  }

  dimension: repayment_plan_type {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.repayment_plan_type ;;
    description: "Type of repayment plan"
  }

  dimension: tax_code {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.tax_code ;;
    description: "Tax code where applicable."
  }

  dimension: tax_vat_code {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.tax_vat_code ;;
    description: "Tax code for VAT where applicable"
  }

  dimension: vat_number {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.vat_number ;;
    description: "VAT number where applicable"
  }

  dimension: exchange_rate_from_local_currency_to_eur {
    type: number
    group_label: "FX"
    sql: ${TABLE}.exchange_rate_from_local_currency_to_eur ;;
    description: "Exchange rate user to convert invoiced amount into EUR, surfaced so we can compare with financial system"
  }

  dimension: exchange_rate_from_local_currency_to_gbp {
    type: number
    group_label: "FX"
    sql: ${TABLE}.exchange_rate_from_local_currency_to_gbp ;;
    description: "Exchange rate user to convert invoiced amount into GBP, surfaced so we can compare with financial system"
  }

  dimension: exchange_rate_from_local_currency_to_usd {
    type: number
    group_label: "FX"
    sql: ${TABLE}.exchange_rate_from_local_currency_to_usd ;;
    description: "Exchange rate user to convert invoiced amount into USD, surfaced so we can compare with financial system"
  }

  dimension: price_amount {
    type: number
    group_label: "Invoice"
    sql: ${TABLE}.price_amount ;;
    description: "Final price charged to the customer for this invoice line item exc sales tax"
  }

  dimension: quantity {
    type: number
    group_label: "Invoice"
    sql: ${TABLE}.quantity ;;
    description: "Usually 1, this is the quantity of items being invoiced for. E.g. SaaS license we say how many seats here."
  }

  dimension: revenue {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.revenue ;;
    description: "Revenue realised from this invoice entry"
  }

  dimension: revenue_eur {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.revenue_eur ;;
    description: "Revenue realised from this invoice entry in EUR"
  }

  dimension: revenue_gbp {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.revenue_gbp ;;
    description: "Revenue realised from this invoice entry in GBP"
  }

  dimension: revenue_usd {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.revenue_usd ;;
    description: "Revenue realised from this invoice entry in USD"
  }

  dimension: tax_amount {
    type: number
    group_label: "Invoice"
    sql: ${TABLE}.tax_amount ;;
    description: "Amount of tax charged for this line item. Same currency as price_currency."
  }

  dimension: tax_rate {
    type: number
    group_label: "Invoice"
    sql: ${TABLE}.tax_rate ;;
    description: "Percentage tax rate used to calculate the tax_amount"
  }

  dimension: is_billing_entity_country_core {
    type: yesno
    group_label: "Customer"
    sql: ${TABLE}.is_billing_entity_country_core ;;
    description: "Whether the legal entity buying the service / equipment is in a core country"
  }

  dimension: is_end_user_country_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.is_end_user_country_core ;;
    description: "Whether the end user of the service / equipment is based in a core country"
  }

  dimension: is_invoiced {
    type: yesno
    group_label: "Invoice"
    sql: ${TABLE}.is_invoiced ;;
    description: "Whether this line item has been invoiced yet. We create the line items in the table BEFORE we issue the invoice to the customer."
  }

  dimension: is_two_invoice {
    type: yesno
    group_label: "Payment"
    sql: ${TABLE}.is_two_invoice ;;
    description: "Whether this invoice is for TWO or not."
  }

  dimension: deel_invoice_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_invoice_id ;;
    description: "The invoice ID if invoiced on Deel"
  }

  dimension: invoicing_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoicing_subsidiary_id ;;
    description: "The invoicing subsidiary ID. This is not null if an invoice is invoiced on Deel"
  }

  dimension: revenue_stream_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.revenue_stream_id ;;
    description: "The ID of the Deel revenue stream that this invoice entry belongs to — is used for revenue reporting."
  }

  dimension: invoicing_subsidiary_currency {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.invoicing_subsidiary_currency ;;
    description: "if an invoice is invoiced on Deel, what is the currency used"
  }

  dimension: revenue_stream_name {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.revenue_stream_name ;;
    description: "The Deel revenue stream name that this invoice entry belongs to — is used for revenue reporting."
  }

  dimension: has_overlap_at_deel_invoices {
    type: yesno
    group_label: "Invoice"
    sql: ${TABLE}.has_overlap_at_deel_invoices ;;
    description: "A boolean Whether this invoice id is "
  }

  dimension: invoicing_subsidiary_exchange_rate {
    type: string
    group_label: "FX"
    sql: ${TABLE}.invoicing_subsidiary_exchange_rate;;
    description: "The Deel revenue stream name that this invoice entry belongs to — is used for revenue reporting."
  }

  dimension: invoice_entry_id_generated {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoice_entry_id_generated;;
    description: "This is largely for invoice entries with deferred billing as we have 'deferred', and thus, repeated a single entry into the number of fanned months. "
  }

  dimension: deel_organization_uuid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_organization_uuid;;
    description: "Unique identifier that allows us to identify same organization between Hofy and Deel platforms."
  }

  dimension: actual_fanned_months {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.actual_fanned_months;;
    description: "How many months a deferred invoice entry was fanned across if it is fanned across multple service periods."
  }

  dimension: is_deferred_and_service_end_date_defaulted {
    type: yesno
    group_label: "Revenue"
    sql: ${TABLE}.is_deferred_and_service_end_date_defaulted;;
    description: "Boolean that indicates if a deferred invoice entry's service_end_date was unavailable and invoice_time was used as a backup instead."
  }

  dimension: is_deferred_and_service_start_date_defaulted {
    type: yesno
    group_label: "Revenue"
    sql: ${TABLE}.is_deferred_and_service_start_date_defaulted;;
    description: "Boolean that indicates if a deferred invoice entry's service_start_date was unavailable and invoice_time was used as a backup instead."
  }

  dimension: is_deel {
    type: yesno
    group_label: "Customer"
    sql: ${TABLE}.is_deel;;
    description: "If the organization is Deel, then returns true. Used to exclude revenue from Deel."
  }

  dimension: is_organization_on_deel {
    type: yesno
    group_label: "Customer"
    sql: ${TABLE}.is_organization_on_deel;;
    description: "If the deel_organization_uuid is not null, then it returns true. I.e. if no identifier, then the organization is on Hofy platform only. "
  }

  dimension_group: revenue_date {
    type: time
    label: "Revenue Dates"
    group_label: "Invoice"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.revenue_date ;;
    description: "When the revenue is recognised, usually at the end of a given month"
  }

  dimension_group: created_at {
    type: time
    label: "Created "
    group_label: "Invoice"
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
    description: "When the invoice entry was created by the system. Not to be confused with invoice_time which is when we actually invoice the customer."
  }

  dimension_group: exchange_rate_date {
    type: time
    label: "Exchange Rate "
    group_label: "FX"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.exchange_rate_date ;;
    description: "Date on which the exchange rate was calculated"
  }

  dimension_group: invoice_date {
    type: time
    label: "Invoice "
    group_label: "Invoice"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.invoice_date ;;
    description: "When the invoice was issued. Its actually a date but the field name is baked in everywhere so we stick with this name."
  }

#}

}

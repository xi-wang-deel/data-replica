view: fact_deel_it_invoices {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_invoices
   -- if prod -- analytics.deel_it.fact_deel_it_invoices
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Invoices mart. Used for understanding how much cash our customers own (accounts receivable).';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: billing_entity_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.billing_entity_id ;;
    description: "UUID for the legal entity being invoiced."
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "ID"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "UUID for the hofy subsidiary making the invoice"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Invoice ID (PK)"
    group_label: "ID"
    html: <a href="[https://admin.app.hofy.com/invoicing/invoices/{{value}}/details](https://admin.app.hofy.com/invoicing/invoices/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.id ;;
    description: "Primary key for the invoice."
  }

  dimension: organization_id {
    type: string
    group_label: "ID"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "UUID for the customer organization of which the billing entity is a part."
  }

  dimension: billing_entity_country_code {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_country_code ;;
    description: "Country code for the legal entity being invoiced"
  }

  dimension: billing_entity_country_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_country_name ;;
    description: "Country name for the legal entity being invoiced"
  }

  dimension: billing_entity_country_region {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_country_region ;;
    description: "Region for the legal entity being invoiced"
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_name ;;
    description: "Name of the legal entity being invoiced"
  }

  dimension: hofy_or_two_invoice_type {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.hofy_or_two_invoice_type ;;
    description: "Whether the invoice was from Hofy or TWO"
  }

  dimension: hofy_quarter_name {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.hofy_quarter_name ;;
    description: "The name of the business quarter when the invoice was issued, used in the visualisation layer"
  }

  dimension: hofy_subsidiary_alias {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.hofy_subsidiary_alias ;;
    description: "Alias for the Hofy subsidiary"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy subsidiary issuing the invoice"
  }

  dimension: invoice_reference {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.invoice_reference ;;
    description: "System generated text description shown on the invoice"
  }

  dimension: organization_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the customer organization"
  }

  dimension: payment_method {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_method ;;
    description: "Payment method used to pay the invoice"
  }

  dimension: payment_provider {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_provider ;;
    description: "Payment provider used to pay the invoice e.g. stripe"
  }

  dimension: payment_session_type {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_session_type ;;
    description: "Stripe specific field, use with caution. Mostly null."
  }

  dimension: payment_terms {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_terms ;;
    description: "Payment terms for the invoice e.g. pay within X days or Y months"
  }

  dimension: payment_timing {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.payment_timing ;;
    description: "Categorisation of payment timing eg on time, 1-7 days late, 8-30 days late. Used for visualisation layer."
  }

  dimension: price_currency {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.price_currency ;;
    description: "Currency of the total_price_amount"
  }

  dimension: status {
    type: string
    group_label: "Invoice"
    sql: ${TABLE}.status ;;
    description: "Overall status of the invoice e.g. paid, open, overdue"
  }

  dimension: two_invoice_type {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.two_invoice_type ;;
    description: "Two invoice type, whether it was recourse or non recourse"
  }

  dimension: two_payment_reference {
    type: string
    group_label: "Payment"
    sql: ${TABLE}.two_payment_reference ;;
    description: "System generated string to give more info on two payments"
  }

  dimension: age_in_days {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.age_in_days ;;
    description: "Number of days since the invoice was issued to the customer"
  }

  dimension: age_in_months {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.age_in_months ;;
    description: "Number of integer months since the invoice was issued to the customer"
  }

  dimension: amount_paid {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.amount_paid ;;
    description: "Amount paid by the customer. If they make multiple payments this values gets updated after each payment. total_price_amount - amount_paid gives the ourstanding accounts receivable."
  }

  dimension: amount_paid_gbp {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.amount_paid_gbp ;;
    description: "Amount paid against the invoice in GBP"
  }

  dimension: count_payment_methods {
    type: number
    group_label: "Payment"
    sql: ${TABLE}.count_payment_methods ;;
    description: "Number of distinct payment methods used"
  }

  dimension: count_payments {
    type: number
    group_label: "Payment"
    sql: ${TABLE}.count_payments ;;
    description: "Number of distinct payments made against this invoice"
  }

  dimension: days_overdue {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.days_overdue ;;
    description: "Number of days since this invoice was due. Different from age_in_days because most invoices have 30 day payment terms. 0 if paid before overdue."
  }

  dimension: days_to_receive_payment {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.days_to_receive_payment ;;
    description: "Number of days from invoice issue to full payment."
  }

  dimension: exchange_rate_from_local_currency_to_gbp {
    type: number
    group_label: "FX"
    sql: ${TABLE}.exchange_rate_from_local_currency_to_gbp ;;
    description: "Exchange rate used to convert invoice amount to GBP, used to compare again financial data."
  }

  dimension: hofy_quarter_reverse_age_sequence {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.hofy_quarter_reverse_age_sequence ;;
    description: "Age of the invoice in quarters based on legacy hofy quarters (which start in feb, offset from normal annual aligned quarters)"
  }

  dimension: open_balance {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.open_balance ;;
    description: "Remaining unpaid balance on the invoice, same as total_price_amount - amount_paid"
  }

  dimension: open_balance_gbp {
    type: number
    group_label: "Accounts Receivable"
    sql: ${TABLE}.open_balance_gbp ;;
    description: "Open balance in GBP"
  }

  dimension: payment_terms_in_days {
    type: number
    group_label: "Payment"
    sql: ${TABLE}.payment_terms_in_days ;;
    description: "Payment terms converted into integer days value"
  }

  dimension: total_price_amount {
    type: number
    group_label: "Invoice"
    sql: ${TABLE}.total_price_amount ;;
    description: "Total price of the invoice"
  }

  dimension: total_price_amount_gbp {
    type: number
    group_label: "Invoice"
    sql: ${TABLE}.total_price_amount_gbp ;;
    description: "Total price amount in GBP"
  }

  dimension: two_amount_paid {
    type: number
    group_label: "Payment"
    sql: ${TABLE}.two_amount_paid ;;
    description: "Amount paid against the invoice by TWO."
  }

  dimension: two_amount_paid_gbp {
    type: number
    group_label: "Payment"
    sql: ${TABLE}.two_amount_paid_gbp ;;
    description: "TWO amount paid in GBP"
  }

  dimension: two_non_recourse_amount {
    type: number
    group_label: "Payment"
    sql: ${TABLE}.two_non_recourse_amount ;;
    description: "Total amount of non recoursable two invoiced"
  }

  dimension: two_recourse_amount {
    type: number
    group_label: "Payment"
    sql: ${TABLE}.two_recourse_amount ;;
    description: "Total amount invoiced to TWO"
  }

  dimension: is_billing_entity_country_core {
    type: yesno
    group_label: "Customer"
    sql: ${TABLE}.is_billing_entity_country_core ;;
    description: "Whether the legal entity being billed is located in a core country"
  }

  dimension: is_credit_note {
    type: yesno
    group_label: "Invoice"
    sql: ${TABLE}.is_credit_note ;;
    description: "Whether the invoice is a credit note where we refund money to our customers"
  }

  dimension: is_two_invoice {
    type: yesno
    group_label: "Payment"
    sql: ${TABLE}.is_two_invoice ;;
    description: "Whether this is a two invoice"
  }

  dimension: was_paid_late {
    type: yesno
    group_label: "Accounts Receivable"
    sql: ${TABLE}.was_paid_late ;;
    description: "Whether the invoice was paid late"
  }

  dimension_group: draft_on {
    type: time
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
    sql: ${TABLE}.draft_on ;;
    description: "Date the invoice was drafted by our system. Invoices are drafted before they are issued, customer doesnt see the invoice till it is issue (see invoice_time or invoice_date)"
  }

  dimension_group: due_date {
    type: time
    label: "Due "
    group_label: "Accounts Receivable"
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
    description: "Date the invoice was due"
  }

  dimension_group: hofy_quarter_start_date {
    type: time
    label: "Hofy Quarter Start "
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
    sql: ${TABLE}.hofy_quarter_start_date ;;
    description: "Date of the start of the hofy quarter in which this invoice was issued"
  }

  dimension_group: invoice_time {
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
    sql: ${TABLE}.invoice_time ;;
    description: "Date the invoice was issued. Note its a date not a timestamp."
  }

  dimension_group: open_on {
    type: time
    label: "Open "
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
    sql: ${TABLE}.open_on ;;
    description: "When the invoice was opened for drafting"
  }

  dimension_group: overdue_on {
    type: time
    label: "Overdue "
    group_label: "Accounts Receivable"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.overdue_on ;;
    description: "Date the invoice became overdue, null if never overdue"
  }

  dimension_group: paid_on {
    type: time
    label: "Paid "
    group_label: "Payment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.paid_on ;;
    description: "Date the invoice was paid in full"
  }

  dimension_group: processing_payment_on {
    type: time
    label: "Processing Payment "
    group_label: "Payment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.processing_payment_on ;;
    description: "Date when we started processing the payment"
  }

  dimension_group: voided_on {
    type: time
    label: "Voided "
    group_label: "Payment"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.voided_on ;;
    description: "Date the invoice was voided, null if not voided"
  }

#}

}

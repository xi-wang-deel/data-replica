view: overdue_invoices {
  sql_table_name:
   -- if dev -- dev_analytics.payments.overdue_invoices
   -- if prod -- analytics.payments.overdue_invoices
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 12/13/24
## Updated date: 01/27/25
## Description: This invoicing model is focused on overdue invoices history. Each line in the table represents information relevant to 1 child invoice on a specific date. To select currently overdue invoices —> apply is_overdue_now filter.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      admin_dash_link,
      status,
      product_category,
      invoice_category,
      contract_type,
      invoice_type,
      payment_method_type,
      days_overdue,
      amount_usd,
      is_overdue_now,
      reporting_date,
      due_date,
      issued_date,
      paid_date,
      organization_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: primary_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.primary_key ;;
    description: "Primary key"
    hidden: yes
  }

  dimension: invoice_id {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Id of an invoice."
  }

  dimension: organization_id {
    group_label: "2) Organization Details"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization"
  }

  dimension: recipient_legal_entity_id {
    group_label: "2) Organization Details"
    type: number
    sql: ${TABLE}.recipient_legal_entity_id ;;
    description: "Invoice reference to the recipient LegalEntity"
  }

  dimension: shield_agreement_datum_id {
    group_label: "3) Contract Details"
    type: number
    sql: ${TABLE}.shield_agreement_datum_id ;;
    description: "From ShieldAgreementDatumContractConnections of invoice contract"
  }

  dimension: contract_id {
    group_label: "3) Contract Details"
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "References public.contract.id"
  }

  dimension: currency {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency to use for invoice — contract currency"
  }

  dimension: invoice_type {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.invoice_type ;;
    description: "Type of invoice"
  }

  dimension: contract_type {
    group_label: "3) Contract Details"
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract"
  }

  dimension: contract_type_main {
    group_label: "3) Contract Details"
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: product_category {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.product_category ;;
    description: "Category of product"
  }

  dimension: invoice_category {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.invoice_category ;;
    description: "Category of invoice"
  }

  dimension: status {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.status ;;
    description: "Original status of the invoice in deel admin, won't match the client platform, so use receivable status for any reporting

    invoice status:
    * cancelled - cancelled invoice
    * credited
    * failed
    * open
    * paid - payment received
    * pending - waiting for payment
    * processed
    * processing
    * preprocessing - in process of payment processing - paid but not yet confirmed,
    * refunded
    * skipped - we should no longer be seeing skipped statuses. It was a historical workaround that removed the need for clients to pay for invoices, however nowadays for issued invoices, we should always be negating them via issuing credit note instead (moving them to credited status if the invoice has not been paid yet) "
  }

  dimension: payment_method_type {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.payment_method_type ;;
    description: "Type of payment method.

    * pull: Deel initiates payment, e.g. automatic debit, etc.
    * push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information"
  }

  dimension: admin_dash_link {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.admin_dash_link ;;
    html: <a href={{ value }} target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{invoice_id}}</a> ;;
    description: "Link to invoice in Admin."
  }

  dimension: amount_lc {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.amount_lc ;;
    description: "Invoice amount in invoice currency"
  }

  dimension: amount_usd {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Invoice amount exchanged to USD using current market FX rate"
  }

  dimension: days_overdue {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.days_overdue ;;
    description: "Days since due date including NetX days"
  }

  dimension: net_x_days {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.net_x_days ;;
    description: "Days until payment due according to NetX terms for org"
  }

  dimension: is_overdue_now {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue_now ;;
    description: "TRUE if invoice is overdue and unpaid now."
  }

  dimension: is_written_off {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_written_off ;;
    description: "Flag to indicate if an invoice has been written off"
  }

  dimension: is_latest_invoice_state {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_latest_invoice_state ;;
    description: "TRUE if the record is the latest for the invoice."
  }

  dimension_group: reporting {
    group_label: "5) Dates and Timestamps"
    type: time
    timeframes: [
      date,
      month,
      quarter,
      day_of_month
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Timestamp when record was created — by design each 10 minutes"
  }

  dimension_group: updated {
    group_label: "5) Dates and Timestamps"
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
    description: "Timestamp when record was updated"
  }

  dimension_group: issued {
    group_label: "5) Dates and Timestamps"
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
    description: "Customer facing date of issuing current invoice"
  }

  dimension_group: due {
    group_label: "5) Dates and Timestamps"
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
    sql: dateadd(day, -${TABLE}.days_overdue, ${reporting_date});;
    description: "Timestamp when invoice is due. Days overdue include NetX terms, while raw due date from table not. TODO: update due_date logic in dbt."
  }

  dimension_group: money_received {
    group_label: "5) Dates and Timestamps"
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
    sql: ${TABLE}.money_received_at ;;
    description: "`timestamp when we received actual payment"
  }

  dimension_group: payment_processed {
    group_label: "5) Dates and Timestamps"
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
    sql: ${TABLE}.payment_processed_at ;;
    description: "Timestamp when we moved the invoice to paid but it is possible that deel has not received the money yet"
  }

  dimension_group: paid {
    group_label: "5) Dates and Timestamps"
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
    description: "Timestamp when client paid"
  }

#}

}

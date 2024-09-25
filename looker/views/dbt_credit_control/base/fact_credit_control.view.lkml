view: fact_credit_control {
  sql_table_name:
   -- if dev -- dev_analytics.payments.fact_credit_control
   -- if prod -- analytics.payments.fact_credit_control
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 06/21/24
## Updated date: 06/21/24
## Description: Table for data about storing overdue invoices.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      organization_name,
      admin_invoice_dash_link,
      admin_org_link,
      invoice_status,
      product_category,
      invoice_category,
      contract_type,
      invoice_type,
      csm,
      netx_type,
      payment_method_type_group,
      collection_stages,
      collection_actions,
      overdue_days_cnt,
      amount_usd,
      is_contractor_payout_blocked,
      is_deposit_refund_blocked,
      is_current_state,
      day_date,
      paid_or_current_date,
      modified_due_date,
      issued_date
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
    hidden: yes
    sql: ${TABLE}.primary_key ;;
    description: "Unique key per each record based on date and invoice_id"
  }

  dimension: invoice_id {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "The id of an invoice"
  }

  dimension: organization_id {
    group_label: "2) Organization Details"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "References public.organization.id.
    When invoice's org is null, uses the root invoice org or the invoice team org or the root invoice team org."
  }

  dimension: shield_agreement_datum_id {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.shield_agreement_datum_id ;;
    description: "ID of the Shield agreement datum"
  }

  dimension: invoice_status {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.invoice_status ;;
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
    * skipped - we should no longer be seeing skipped statuses. It was a historical workaround that removed the need for clients to pay for invoices, however nowadays for issued invoices, we should always be negating them via issuing credit note instead (moving them to credited status if the invoice has not been paid yet)"
  }

  dimension: product_category {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.product_category ;;
    description: "Custom product category based on contract type or invoice type."
  }

  dimension: invoice_category {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.invoice_category ;;
    description: "Custom invoice category based on invoice type."
  }

  dimension: contract_type {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: invoice_type {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.invoice_type ;;
    description: "Invoice type"
  }

  dimension: organization_name {
    group_label: "2) Organization Details"
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization when registering on Deel platform"
  }

  dimension: screening_status {
    group_label: "2) Organization Details"
    type: string
    sql: ${TABLE}.screening_status ;;
    description: "Indicates the screening result of the organization"
  }

  dimension: admin_org_link {
    group_label: "2) Organization Details"
    type: string
    sql: ${TABLE}.admin_org_link ;;
    description: "Link to the Org profile in Deel Admin."
  }

  dimension: csm {
    group_label: "2) Organization Details"
    type: string
    sql: ${TABLE}.csm ;;
    description: "The name of csm."
  }

  dimension: netx_type {
    group_label: "2) Organization Details"
    type: string
    sql: ${TABLE}.netx_type ;;
    description: "To indicate the type of payment terms set, where N/A means no payment terms set."
  }

  dimension: admin_invoice_dash_link {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.admin_invoice_dash_link ;;
    description: "Admin dashboard url link to invoice"
  }

  dimension: payment_method_type_group {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.payment_method_type_group ;;
    description: "Type of payment method.
    * pull: Deel initiates payment, e.g. automatic debit, etc.
    * push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information"
  }

  dimension: collection_stages {
    group_label: "3) Process Details"
    type: string
    sql: ${TABLE}.collection_stages ;;
    description: "Collection process is divided into steps and the onboarding step, in each step we escalate the collection step until the point we can stop giving service to the customer."
  }

  dimension: collection_actions {
    group_label: "3) Process Details"
    type: string
    sql: ${TABLE}.collection_actions ;;
    description: "The list of actions team should perform based on overdue days."
  }

  dimension: current_overdue_days_cnt {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.current_overdue_days_cnt ;;
    description: "The current number of days in overdue status."
  }

  dimension: overdue_days_cnt {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.overdue_days_cnt ;;
    description: "The current number of days in overdue status.     "
  }

  dimension: amount_usd {
    group_label: "1) Invoice Details"
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Invoice amount in USD"
  }

  dimension: is_contractor_payout_blocked {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_contractor_payout_blocked ;;
    description: "Indicates if contractor payouts are blocked"
  }

  dimension: is_deposit_refund_blocked {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_deposit_refund_blocked ;;
    description: "Indicates if deposit refunds are blocked"
  }

  dimension: is_week_last_day_or_now {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_week_last_day_or_now ;;
    description: "Indicates if it's the last day of the week or the current date."
  }

  dimension: is_month_last_day_or_now {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: is_quarter_last_day_or_now {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_quarter_last_day_or_now ;;
    description: "Indicates if it's the last day of the quarter or the current date."
  }

  dimension: is_year_last_day_or_now {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_year_last_day_or_now ;;
    description: "Indicates if it's the last day of the year or the current date."
  }

  dimension: is_current_state {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_current_state ;;
    description: "If True — it shows currently overdue invoices."
  }

  dimension_group: day {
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
    sql: ${TABLE}.date ;;
    description: "Day that the organization's activity occurred. We leverage multiple activity tables in building this final output, time based dimensionality may be specific to the metric included."
  }

  dimension: paid_or_current_date {
    group_label: "5) Dates and Timestamps"
    type: date
    sql: ${TABLE}.paid_or_current_date ;;
    description: "For currently paid invoices shows paid date, for currently overdue — current date."
  }

  dimension: modified_due_date {
    group_label: "5) Dates and Timestamps"
    type: date
    sql: ${TABLE}.modified_due_date ;;
    description: "Modified child invoice due date which takes into account NetX payment terms."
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
    description: "Timestamp when the invoice was issued"
  }

  dimension: overdue_days_bucket {
    group_label: "1) Invoice Details"
    type: string
    sql: ${TABLE}.overdue_days_bucket ;;
    description: "Buckets based on day diff between paid date/current date and due date."
  }

  dimension: has_blocked_withdrawals_from_balance {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.has_blocked_withdrawals_from_balance ;;
    description: "To indicate if organisation has blocked withdrawals from balance."
  }

  dimension: is_written_off {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.is_written_off ;;
    description: "To indicate if organisation is written-off."
  }

  dimension: has_entities_w_gp_early_payouts_allowed {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_gp_early_payouts_allowed ;;
    description: "Signals if early payouts are allowed upon unpaid GP invoices."
  }

  dimension: has_entities_w_gp_notifications_enabled {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_gp_notifications_enabled ;;
    description: "Signals if notifications should be sent and shown when GP payouts are expected to be blocked."
  }

  dimension: has_entities_w_eor_early_payouts_allowed {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_eor_early_payouts_allowed ;;
    description: "Signals if early payouts are allowed upon unpaid EOR invoices."
  }

  dimension: has_entities_w_eor_notifications_enabled {
    group_label: "4) Booleans"
    type: yesno
    sql: ${TABLE}.has_entities_w_eor_notifications_enabled ;;
    description: "Signals if notifications should be sent and shown when EOR payouts are expected to be blocked."
  }

  dimension: credit_score_probability {
    group_label: "2) Organization Details"
    type: number
    sql: ${TABLE}.credit_score_probability ;;
    description: "Prediction whether an organization will not pay the invoice in the next 3 months. Value between 0 and 1. Is visible only for deel admins."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}

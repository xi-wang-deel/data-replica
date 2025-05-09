view: peo_packages_funding {
  sql_table_name:
   -- if dev -- dev_analytics.payments.peo_packages_funding
   -- if prod -- analytics.payments.peo_packages_funding
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:05/08/25;;
## Updated date:05/08/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: company_name {
    type: string
    sql: ${TABLE}.company_name ;;
    description: "The name of the organization when registering on Deel platform"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Id of the org related to the package"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal Entity Name of the peo package"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal Entity Id of the peo package"
  }

  dimension: credit_control_tags_list {
    type: string
    sql: ${TABLE}.credit_control_tags_list ;;
    description: "A list of human readable tag labels."
  }

  dimension: csm {
    type: string
    sql: ${TABLE}.csm ;;
    description: "User name of the CSM agent/team"
  }

  dimension: payment_package_created_date {
    type: date
    sql: ${TABLE}.payment_package_created_date ;;
    description: "Date the package was created at"
  }

  dimension: payment_package_due_date {
    type: date
    sql: ${TABLE}.payment_package_due_date ;;
    description: "Date the package was due at"
  }

  dimension: payment_package_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.payment_package_id ;;
    description: "Id of the payment package"
  }

  dimension: payment_package_name {
    type: string
    sql: ${TABLE}.payment_package_name ;;
    description: "Name of the payment package"
  }

  dimension: payment_package_status {
    type: string
    sql: ${TABLE}.payment_package_status ;;
    description: "Calculated basing on payment requests status updates"
  }

  dimension: payroll_cycle_start {
    type: date
    sql: ${TABLE}.payroll_cycle_start ;;
    description: "start date of payroll cycle for which payment package is created"
  }

  dimension: payroll_cycle_end {
    type: date
    sql: ${TABLE}.payroll_cycle_end ;;
    description: "End date of payroll cycle for which payment package is created"
  }

  dimension: payout_type {
    type: string
    sql: ${TABLE}.payout_type ;;
    description: "Payout type of the payment package"
  }

  dimension: payroll_currency {
    type: string
    sql: ${TABLE}.payroll_currency ;;
    description: "The currency that the payment was made. Uses ISO-4217 format."
  }

  dimension: payroll_amount_wo_liabilities {
    type: number
    sql: ${TABLE}.payroll_amount_wo_liabilities ;;
    description: "Total amount of the payment request, not including liabilities"
  }

  dimension: payment_status {
    type: string
    sql: ${TABLE}.payment_status ;;
    description: "Status of the peo package. It's approved when the invoice is being processed, and null otherwise."
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Invoice id of invoice included in the package"
  }

  dimension: invoice_admin_dash_link {
    type: string
    sql: ${TABLE}.invoice_admin_dash_link ;;
    description: "Admin link for the invoice"
  }

  dimension: invoice_status {
    type: string
    sql: ${TABLE}.invoice_status ;;
    description: "Satatus of the invoice included in the package"
  }

  dimension: payment_method_type {
    type: string
    sql: ${TABLE}.payment_method_type ;;
    description: "Type of payment method for the invoice

* pull: Deel initiates payment, e.g. automatic debit, etc.
* push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information"
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "Name of the method used for payment in the invoice"
  }

  dimension: invoice_due_date {
    type: date
    sql: ${TABLE}.invoice_due_date ;;
    description: "Date the invoice included in the package is due"
  }

  dimension_group: invoice_paid_at {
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
    sql: ${TABLE}.invoice_paid_at ;;
    description: "Date the invoice included in the package was paid"
  }

  dimension_group: invoice_money_received_at {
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
    sql: ${TABLE}.invoice_money_received_at ;;
    description: "Date the money for the invoice included in the package was received"
  }

  dimension: invoice_currency {
    type: string
    sql: ${TABLE}.invoice_currency ;;
    description: "Currency for the invoice included in the package"
  }

  dimension: invoice_amount {
    type: number
    sql: ${TABLE}.invoice_amount ;;
    description: "Amount of the invoice included in the package"
  }

  dimension: is_blocked_by_credit_control {
    type: yesno
    sql: ${TABLE}.is_blocked_by_credit_control ;;
    description: "Flags if the package is blocked by credit  control"
  }

#}

}

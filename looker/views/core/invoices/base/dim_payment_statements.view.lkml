include: "/looker/views/core/invoices/refined/+custom_invoice_fields.view.lkml"

view: dim_payment_statements {
  extends: [custom_invoice_fields]
  sql_table_name:
   -- if dev -- dev_analytics.core.dim_payment_statements
   -- if prod -- analytics.core.dim_payment_statements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:04/21/25;;
## Updated date:04/21/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: invoice_id {
      type: string
      group_label: "IDs"
      primary_key: yes
      sql: ${TABLE}.invoice_id ;;
      description: "Primary key"
    }

    dimension: contract_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.contract_id ;;
      description: "References public.contract.id"
    }

    dimension: contractor_profile_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.contractor_profile_id ;;
      description: "References public.profile.id for contractor profile type"
    }

    dimension: profile_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.profile_id ;;
      description: "References public.profile.id"
    }

    dimension: parent_invoice_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.parent_invoice_id ;;
      description: "When not null, this is the root invoice when part of a mass-payment invoice.

      Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
      However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
      Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)

      See the definition for is_parent_invoice for more information."
    }

    dimension: transaction_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.transaction_id ;;
      description: "Reference to transaction table (incoming transaction for client balance), public.transaction.id"
    }

    dimension: contractor_tx_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.contractor_tx_id ;;
      description: "Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id"
    }

    dimension: organization_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.organization_id ;;
      description: "References public.organization.id"
    }

    dimension: team_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.team_id ;;
      description: "References public.teams.id"
    }

    dimension: eor_team_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.eor_team_id ;;
      description: "References public.teams.id"
    }

    dimension: payment_method_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.payment_method_id ;;
      description: "References public.paymentmethods.id"
    }

    dimension: organization_payment_terms_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.organization_payment_terms_id ;;
      description: "referencing the organization payment terms used to calculate the statement due date, public.organization_payment_terms.id"
    }

    dimension: reactivated_invoice_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.reactivated_invoice_id ;;
      description: "id of new invoice created on reactivation"
    }

    dimension: automation_rule_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.automation_rule_id ;;
      description: "References public.automationrules.id"
    }

    dimension: autopay_rule_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.autopay_rule_id ;;
      description: "References public.automationrules.id"
    }

    dimension: invoice_oid {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.invoice_oid ;;
      description: "alphanumeric id (also used as slug name for invoice)"
    }

    dimension: autopilot_root_invoice_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.autopilot_root_invoice_id ;;
      description: ""
    }

    dimension: recipient_legal_entity_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.recipient_legal_entity_id ;;
      description: "Legal entity id of invoice recipient, public.legalentities.id"
    }

    dimension: moved_to_processing_by_user_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.moved_to_processing_by_user_id ;;
      description: "References public.users.id"
    }

    dimension: sender_legal_entity_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.sender_legal_entity_id ;;
      description: "Legal entity id of invoice sender, public.legalentities.id"
    }

    dimension: proof_of_payment_file_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.proof_of_payment_file_id ;;
      description: "References public.files.id"
    }

    dimension: shield_msa_invoice_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.shield_msa_invoice_id ;;
      description: "Shield msa invoice id. References public.invoice.id."
    }

    dimension: external_transaction_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.external_transaction_id ;;
      description: "External payment system transaction id from stripe | paypal | wire transfer ref"
    }

    dimension: refund_for {
      type: string
      sql: ${TABLE}.refund_for ;;
      description: "this invoice refunds the invoice with the mentioned id"
    }

    dimension: contract_type {
      type: string
      sql: ${TABLE}.contract_type ;;
      description: "Type of contract (payg tasks, time based, etc.)"
    }

    dimension: contract_type_group {
      type: string
      sql: ${TABLE}.contract_type_group ;;
      description: "Shows the type of contract. There are 4 main contract type groupings deel has;
      1. IC
      a. Pay as you go: pay_as_you_go_time_based, payg_tasks
      b. Fixed-term contract: ongoing_time_based
      c. Milestone: payg_milestones
      2. EOR: eor
      3. Direct Employee
      a. GP: global_payroll
      b. HRIS: hris_direct_employee
      C. CMOD: contractor_outside_deel
      4. PEO: peo
      5. CMOD: Contractors managed outside of Deel"
    }

    dimension: contract_type_main {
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

    dimension: source_of_revenue {
      type: string
      sql: ${TABLE}.source_of_revenue ;;
      description: "If revenue is from invoice total or only certain items on it"
    }

    dimension: skipped_reason {
      type: string
      sql: ${TABLE}.skipped_reason ;;
      description: "The reason why an invoice was skipped"
    }

    dimension: credit_reason {
      type: string
      sql: ${TABLE}.credit_reason ;;
      description: "Reason for a credit note to be created"
    }

    dimension: type {
      type: string
      sql: ${TABLE}.type ;;
      description: "Invoice type"
    }

    dimension: status {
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
      * skipped - we should no longer be seeing skipped statuses. It was a historical workaround that removed the need for clients to pay for invoices, however nowadays for issued invoices, we should always be negating them via issuing credit note instead (moving them to credited status if the invoice has not been paid yet)"
    }

    dimension: shield_shielded_status {
      type: string
      sql: ${TABLE}.shield_shielded_status ;;
      description: ""
    }

    dimension: reconciliation_status {
      type: string
      sql: ${TABLE}.reconciliation_status ;;
      description: "Represents the reconciliation status of the payment statement"
    }

    dimension: currency {
      type: string
      sql: ${TABLE}.currency ;;
      description: "currency to use for invoice (contract currency)"
    }

    dimension: payment_currency {
      type: string
      sql: ${TABLE}.payment_currency ;;
      description: "currency to use for receipts (client paid)"
    }

    dimension: payment_method {
      type: string
      sql: ${TABLE}.payment_method ;;
      description: "method used to pay for this invoice"
    }

    dimension: approval_required_reason {
      type: string
      sql: ${TABLE}.approval_required_reason ;;
      description: "Reason for approval being required"
    }

    dimension: filename {
      type: string
      sql: ${TABLE}.filename ;;
      description: "custom filename to use"
    }

    dimension: ref {
      type: string
      sql: ${TABLE}.ref ;;
      description: "external invoice reference"
    }

    dimension: description {
      type: string
      sql: ${TABLE}.description ;;
      description: "Extra text description to show in list"
    }

    dimension: admin_dash_link {
      type: string
      sql: ${TABLE}.admin_dash_link ;;
      description: ""
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
    }

    dimension: cancellation_reason {
      type: string
      sql: ${TABLE}.cancellation_reason ;;
      description: "Reason for invoice cancellation"
    }

    dimension: payment_method_type {
      type: string
      sql: ${TABLE}.payment_method_type ;;
      description: "Type of payment method.

      * pull: Deel initiates payment, e.g. automatic debit, etc.
      * push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information"
    }

    dimension: domain {
      type: string
      sql: ${TABLE}.domain ;;
      description: "Invoice Domain - invoice attribution to a product"
    }

    dimension: netx_description {
      type: string
      sql: ${TABLE}.netx_description ;;
      description: "Most recent active organization payment terms description, example Net 30, Net 15."
    }

    dimension: netx_type {
      type: string
      sql: ${TABLE}.netx_type ;;
      description: "Most recent active organization payment terms type"
    }

    dimension: invoice_pdf_document_label {
      type: string
      sql: ${TABLE}.invoice_pdf_document_label ;;
      description: ""
    }

    dimension: shield_exchange_fee {
      type: number
      sql: ${TABLE}.shield_exchange_fee ;;
      description: "shield exchange fee determined by payment method currency"
    }

    dimension: sub_total {
      type: number
      sql: ${TABLE}.sub_total ;;
      description: "sum of the amounts of hourly and service reports"
    }

    dimension: total_tax {
      type: number
      sql: ${TABLE}.total_tax ;;
      description: "sum of line level taxes associated with hourly and service reports (in line_item_taxes table)"
    }

    dimension: amount {
      type: number
      sql: ${TABLE}.amount ;;
      description: "subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes"
    }

    dimension: payment_amount {
      type: number
      sql: ${TABLE}.payment_amount ;;
      description: "payment amount in the payment currency"
    }

    dimension: invoice_local_currency_rate {
      type: number
      sql: ${TABLE}.invoice_local_currency_rate ;;
      description: "Currency conversion rate to local currency"
    }

    dimension: invoice_payment_local_currency_rate {
      type: number
      sql: ${TABLE}.invoice_payment_local_currency_rate ;;
      description: "Currency conversion rate to payment currency"
    }

    dimension: fx_exchange_fee_local_currency {
      type: number
      sql: ${TABLE}.fx_exchange_fee_local_currency ;;
      description: "exchange fee associated with the invoice in payment currency"
    }

    dimension: conversion_rate {
      type: number
      sql: ${TABLE}.conversion_rate ;;
      description: "conversion rate of invoice amount from original currency to target currency"
    }

    dimension: payment_conversion_rate {
      type: number
      sql: ${TABLE}.payment_conversion_rate ;;
      description: "conversion rate of payment amount from original currency to target currency"
    }

    dimension: amount_usd {
      type: number
      value_format: "$0.00"
      sql: ${TABLE}.amount_usd ;;
      description: "Invoice amount in USD"
    }

    dimension: payment_amount_usd {
      type: number
      value_format: "$0.00"
      sql: ${TABLE}.payment_amount_usd ;;
      description: "Invoice payment amount in USD"
    }

    dimension: fx_exchange_fee_usd {
      type: number
      value_format: "$0.00"
      sql: ${TABLE}.fx_exchange_fee_usd ;;
      description: "FX exchange fee associated with the invoice in USD"
    }

    dimension: reconciled_amount {
      type: number
      sql: ${TABLE}.reconciled_amount ;;
      description: "Real reconciled amount of the payment statement, sum of all the related payment transactions."
    }

    dimension: actual_amount_paid {
      type: number
      sql: ${TABLE}.actual_amount_paid ;;
      description: "amount received in the payment currency"
    }

    dimension: exchange_fee {
      type: number
      sql: ${TABLE}.exchange_fee ;;
      description: "exchange fee determined by invoice and payment currencies"
    }

    dimension: fee {
      type: number
      sql: ${TABLE}.fee ;;
      description: "fee related to Invoice->payment_method, setting on pay for invoice (one of Invoice->paymentFees value)"
    }

    dimension: deel_fee {
      type: number
      sql: ${TABLE}.deel_fee ;;
      description: "fees to pay to deel (in USD)"
    }

    dimension: adjustment {
      type: number
      sql: ${TABLE}.adjustment ;;
      description: "extra amount adjustment"
    }

    dimension: fee_credit_applied {
      type: number
      sql: ${TABLE}.fee_credit_applied ;;
      description: "Invoice credit applied to the amount (lc)"
    }

    dimension: provider_variable {
      type: number
      sql: ${TABLE}.provider_variable ;;
      description: ""
    }

    dimension: invoice_fx_risks {
      type: number
      sql: ${TABLE}.invoice_fx_risks ;;
      description: "(1/2) rate metadata for 'fx_risks' used in revenue models for fx rate attached to invoice. When absent we choose fx conversion
      second field that can be filled on invoice metadata"
    }

    dimension: invoice_fx_risk {
      type: number
      sql: ${TABLE}.invoice_fx_risk ;;
      description: "(2/2) rate metadata for 'fx_risk' used in revenue models for fx rate attached to invoice. When absent we choose fx conversion
      second field that can be filled on invoice metadata."
    }

    dimension: num_refunds_issued {
      type: number
      sql: ${TABLE}.num_refunds_issued ;;
      description: "Count of refunds issued for a particular invoice."
    }

    dimension: total_refunded_amount_usd {
      type: string
      sql: ${TABLE}.total_refunded_amount_usd ;;
      description: "Total amount refunded against an invoice, converted to USD based on internal Deel FX rates"
    }

    dimension: refund_amount_lc {
      type: number
      sql: ${TABLE}.refund_amount_lc ;;
      description: "Total amount refunded against an invoice, in local currency"
    }

    dimension: netx_days_until_payment_due {
      type: number
      sql: ${TABLE}.netx_days_until_payment_due ;;
      description: "Number of days until invoice is due"
    }

    dimension: is_parent_invoice {
      type: yesno
      sql: ${TABLE}.is_parent_invoice ;;
      description: "Whether or not the invoice is considered a parent invoice.
      A parent invoice is an invoice whose contract ID is -223 or -200 (Engineering's definition) or -218 (refund statement, we add this contract id for analytics purposes)."
    }

    dimension: preserve {
      type: yesno
      sql: ${TABLE}.preserve ;;
      description: "when true this invoice won’t be invalidated"
    }

    dimension: is_auto {
      type: yesno
      sql: ${TABLE}.is_auto ;;
      description: ""
    }

    dimension: skip_releasing_balance {
      type: yesno
      sql: ${TABLE}.skip_releasing_balance ;;
      description: "Whether or not to skip releasing balance"
    }

    dimension: is_sealed {
      type: yesno
      sql: ${TABLE}.is_sealed ;;
      description: "Whether or not the invoice is sealed"
    }

    dimension: shield_is_prepared {
      type: yesno
      sql: ${TABLE}.shield_is_prepared ;;
      description: "Whether or not shield is prepared"
    }

    dimension: sharing_enabled {
      type: yesno
      sql: ${TABLE}.sharing_enabled ;;
      description: "boolean to specify whether the payment sharing feature is enabled"
    }

    dimension: can_release_funds {
      type: yesno
      sql: ${TABLE}.can_release_funds ;;
      description: "boolean to specify whether the invoice funds can be released to the invoice beneficiary"
    }

    dimension: is_organization_payment {
      type: yesno
      sql: ${TABLE}.is_organization_payment ;;
      description: "to easily filter root invoices containing only global organization invoices and are not related to any specific team"
    }

    dimension: is_paid {
      type: yesno
      sql: ${TABLE}.is_paid ;;
      description: "Whether or not the invoice is paid"
    }

    dimension: is_early_paid {
      type: yesno
      sql: ${TABLE}.is_early_paid ;;
      description: "is invoice was early paid to contractor"
    }

    dimension: is_paid_to_contractor {
      type: yesno
      sql: ${TABLE}.is_paid_to_contractor ;;
      description: "true when money from invoice payment paid to contractor"
    }

    dimension: is_written_off {
      type: yesno
      sql: ${TABLE}.is_written_off ;;
      description: "Flag to indicate if an invoice has been written off"
    }

    dimension: terminate_contract_after_payment {
      type: yesno
      sql: ${TABLE}.terminate_contract_after_payment ;;
      description: "indicates whether to terminate contarct after payment or not"
    }

    dimension: is_payable_off_platform {
      type: yesno
      sql: ${TABLE}.is_payable_off_platform ;;
      description: "Flag to indicate if invoice is paid outside the platform"
    }

    dimension: is_paid_with_auto_billing {
      type: yesno
      sql: ${TABLE}.is_paid_with_auto_billing ;;
      description: "Whether or not the payment statement was paid with auto billing"
    }

    dimension_group: released_by {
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
      sql: ${TABLE}.released_by_date ;;
      description: "when the contractor money is released"
    }

    dimension_group: period_end {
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
      sql: ${TABLE}.period_end ;;
      description: "End of the period"
    }

    dimension_group: period_start {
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
      sql: ${TABLE}.period_start ;;
      description: "Start of the period"
    }

    dimension_group: first_refund_issued {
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
      sql: ${TABLE}.first_refund_issued_date ;;
      description: "Date of the first refund issued against an invoice"
    }

    dimension_group: last_refund_issued {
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
      sql: ${TABLE}.last_refund_issued_date ;;
      description: "Date of the most recent refund issued against an invoice"
    }

    dimension_group: due {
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
      description: "timestamp when invoice is due"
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
      sql: ${TABLE}.issued_at ;;
      description: "Timestamp when the invoice was issued"
    }

    dimension_group: paid {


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
      description: "timestamp when client paid"
    }

    dimension_group: money_received {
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
      description: "timestamp when we received actual payment"
    }

    dimension_group: payment_processed {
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
      description: "timestamp when we moved the invoice to paid but it is possible that deel has not received the money yet"
    }

    dimension_group: processed {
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
      sql: ${TABLE}.processed_at ;;
      description: "date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status"
    }

    dimension_group: charge_back {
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
      sql: ${TABLE}.charge_back ;;
      description: "Timestamp of charge back"
    }

    dimension_group: cancelled {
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
      sql: ${TABLE}.cancelled_at ;;
      description: "Timestamp when the invoice was cancelled"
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
      description: "Timestamp when the invoice record was created"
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
      description: "Timestamp when the invoice record was last updated"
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
      description: "Timestamp when the invoice record was soft-deleted"
    }

    dimension: user_rates {
      type: string
      sql: ${TABLE}.user_rates ;;
      description: "exchange rates that will cover/hide exchange fees"
    }

    dimension: payment_method_fees {
      type: string
      sql: ${TABLE}.payment_method_fees ;;
      description: "Fees associated with payment method"
    }

    dimension: beneficiary_details {
      type: string
      sql: ${TABLE}.beneficiary_details ;;
      description: "Details of the beneficiary"
    }

    dimension: currency_rates {
      type: string
      sql: ${TABLE}.currency_rates ;;
      description: "currency exchange rate when this invoice was created"
    }

    dimension: payment_fees {
      type: string
      sql: ${TABLE}.payment_fees ;;
      description: "list of all related fees (deel, wire transfer etc)"
    }

    dimension: exchange_fees {
      type: string
      sql: ${TABLE}.exchange_fees ;;
      description: "list of all payment exchange fees"
    }

    dimension: fx_fees_params {
      type: string
      sql: ${TABLE}.fx_fees_params ;;
      description: "Exchange fees parameters"
    }

  dimension: receivable_status {
    description: "Real invoice status (pending / processing / overdue) that matches what client sees in the platform"
    type: string
    sql: ${TABLE}.RECEIVABLE_STATUS ;;
  }

  dimension: admin_invoice_cycle_type {
    type: string
    description: "Type of Invoice Cycle as shows up on Contract Details - Payment Cycles modal in admin"
    sql: ${TABLE}.ADMIN_INVOICE_CYCLE_TYPE ;;
  }

  dimension: billing_service_scope {
    type: string
    sql: ${TABLE}.BILLING_SERVICE_SCOPE ;;
    description: "Name of settings scope."
  }

  dimension: early_payout_fee {
    type: number
    sql: ABS(${TABLE}.EARLY_PAYOUT_FEE) ;;
    description: "Early Payout Fee"
  }

  dimension: pro_rata_percentage {
    description: "Invoice amount divided by the sum of invoice amount plus abs(pro_rata)"
    type: number
    sql: ${TABLE}.PRO_RATA_PERCENTAGE ;;
  }



#}

  }

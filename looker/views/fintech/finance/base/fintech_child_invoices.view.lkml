view: fintech_child_invoices {
  sql_table_name:
   -- if dev -- dev_analytics.finance.fintech_child_invoices
   -- if prod -- analytics.finance.fintech_child_invoices
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:08/05/24;;
## Updated date:08/05/24;;
## Description:'Child Invoice Fintech Data';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Id of the invoice"
  }

  dimension: contract_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_id ;;
    description: "References public.contract.id"
  }

  dimension: contractor_profile_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contractor_profile_id ;;
    description: "References public.profile.id for contractor profile type"
  }

  dimension: organization_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "References public.organization.id.
When invoice's org is null, uses the root invoice org or the invoice team org or the root invoice team org."
  }

  dimension: parent_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.parent_invoice_id ;;
    description: "When not null, this is the root invoice when part of a mass-payment invoice.

Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)

See the definition for is_parent_invoice for more information."
  }

  dimension: adjusted_parent_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.adjusted_parent_invoice_id ;;
    description: "Child invoices with payment_method = 'internal' have 2 parent invoices: the 'normal' parent_invoice and the msa parent invoice (shield_parent_invoice_id)
When aggregating shield invoices, we should almost always use the shield_parent_invoice_id.
The adjusted_shield_parent_invoice_id will use the shield_parent_invoice_id for internal invoices and the parent_invoice_id for the rest.          "
  }

  dimension: contractor_tx_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contractor_tx_id ;;
    description: "Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id"
  }

  dimension: shield_child_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.shield_child_invoice_id ;;
    description: "invoice_id of shield child invoice linked through shield_msa_invoice_id (fact_invoices) OR shield_source_contract_id (hourly_report)"
  }

  dimension: shield_parent_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.shield_parent_invoice_id ;;
    description: "parent_invoice_id of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)"
  }

  dimension: shield_contract_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.shield_contract_id ;;
    description: "Contract_id of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)"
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

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Invoice type"
  }

  dimension: shield_payment_method {
    type: string
    sql: ${TABLE}.shield_payment_method ;;
    description: "Payment method of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "Shows the provider name"
  }

  dimension: contract_aggregation {
    type: string
    sql: ${TABLE}.contract_aggregation ;;
    description: "EOR, GP or IC. Logic copied from revenue looker dashboard"
  }

  dimension: amount {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.amount ;;
    description: "subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes"
  }

  dimension: amount_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.amount_usd ;;
    description: "Invoice amount in USD"
  }

  dimension: payment_amount {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.payment_amount ;;
    description: "payment amount in the payment currency"
  }

  dimension: payment_amount_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.payment_amount_usd ;;
    description: "Invoice payment amount in USD"
  }

  dimension: exchange_fees {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.exchange_fees ;;
    description: "exchange fee determined by invoice and payment currencies"
  }

  dimension: fx_rate {
    type: number
    group_label: " Rates"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_rate ;;
    description: "FX rate used for invoice amount"
  }

  dimension: fx_rate_payment {
    type: number
    group_label: " Rates"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_rate_payment ;;
    description: "FX rate used for invoice payment amount"
  }

  dimension: adjustment_vat {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.adjustment_vat ;;
    description: "extra amount adjustment"
  }

  dimension: employee_funding_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.employee_funding_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')"
  }

  dimension: employee_funding_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.employee_funding_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')"
  }

  dimension: salary_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.salary_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('work')"
  }

  dimension: salary_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.salary_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('work')"
  }

  dimension: employer_cost_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.employer_cost_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')"
  }

  dimension: employer_cost_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.employer_cost_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')"
  }

  dimension: deposit_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.deposit_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('gp_deposit', 'deposit')"
  }

  dimension: deposit_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.deposit_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('gp_deposit', 'deposit')"
  }

  dimension: to_contractor_balance_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.to_contractor_balance_lc ;;
    description: "Amount sent do contractor balance, in LC"
  }

  dimension: to_contractor_balance_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.to_contractor_balance_usd ;;
    description: "Amount sent do contractor balance, in USD"
  }

  dimension: others_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.others_lc ;;
    description: "Total (LC) from invoice hourly report, all types not categorized"
  }

  dimension: others_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.others_usd ;;
    description: "Total (USD) from invoice hourly report, all types not categorized          "
  }

  dimension: peo_amount_lc {
    type: number
    group_label: " LC"
    value_format_name: usd
    sql: ${TABLE}.peo_amount_lc ;;
    description: "Invoice amount (LC) when invoice.type = 'PEO'"
  }

  dimension: peo_amount_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.peo_amount_usd ;;
    description: "Invoice amount (USD) when invoice.type = 'PEO'"
  }

  dimension: prepaid_funding_amount_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.prepaid_funding_amount_lc ;;
    description: "Invoice amount (LC) when invoice.type = 'PREPAID_BILLING_FUNDING_STATEMENT'"
  }

  dimension: prepaid_funding_amount_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.prepaid_funding_amount_usd ;;
    description: "Invoice amount (USD) when invoice.type = 'PREPAID_BILLING_FUNDING_STATEMENT'                    "
  }

  dimension: refunded_revenue_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.refunded_revenue_lc ;;
    description: "The invoice amount when status = 'refunded' and contract_id < 0
    Negative contracts are revenue only contracts"
  }

  dimension: refunded_revenue_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.refunded_revenue_usd ;;
    description: "The invoice amount_usd when status = 'refunded' and contract_id < 0
    Negative contracts are revenue only contracts"
  }

  dimension: outstanding_balance_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.outstanding_balance_lc ;;
    description: "Invoice amount (LC) when invoice.contract_id = -217"
  }

  dimension: outstanding_balance_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.outstanding_balance_usd ;;
    description: "Invoice amount (USD) when invoice.contract_id = -217  "
  }


  dimension: deel_shield_fee_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.deel_shield_fee_lc ;;
    description: "Deel shield fee, Revenue stream id ('5') realized by deel, in LC"
  }

  dimension: deel_shield_fee_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.deel_shield_fee_usd ;;
    description: "Deel shield fee, Revenue stream id ('5') realized by deel, in USD          "
  }

  dimension: late_payment_fee_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.late_payment_fee_lc ;;
    description: "Revenue stream id ('17') realized by deel, in LC"
  }

  dimension: late_payment_fee_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.late_payment_fee_usd ;;
    description: "Revenue stream id ('17') realized by deel, in USD  "
  }

  dimension: contractor_saas_fees_revenue_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.contractor_saas_fees_revenue_lc ;;
    description: "Revenue stream id ('28') realized by deel, in LC"
  }

  dimension: contractor_saas_fees_revenue_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.contractor_saas_fees_revenue_usd ;;
    description: "Revenue stream id ('28') realized by deel, in USD"
  }

  dimension: contractor_service_fees_revenue_lc {
    type: number
      group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.contractor_service_fees_revenue_lc ;;
    description: "Revenue stream id ('29') realized by deel, in LC"
  }

  dimension: contractor_service_fees_revenue_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.contractor_service_fees_revenue_usd ;;
    description: "Revenue stream id ('29') realized by deel, in USD"
  }

  dimension: eor_management_fee_lc {
    type: number
      group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.eor_management_fee_lc ;;
    description: "Revenue stream id ('9') realized by deel, in LC"
  }

  dimension: eor_management_fee_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.eor_management_fee_usd ;;
    description: "Revenue stream id ('9') realized by deel, in USD"
  }

  dimension: other_eor_revenue_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.other_eor_revenue_lc ;;
    description: "Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in LC"
  }

  dimension: other_eor_revenue_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.other_eor_revenue_usd ;;
    description: "Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in USD"
  }

  dimension: eor_immigration_services_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.eor_immigration_services_lc ;;
    description: "Revenue stream id ('38') realized by deel, in LC"
  }

  dimension: eor_immigration_services_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.eor_immigration_services_usd ;;
    description: "Revenue stream id ('38') realized by deel, in USD"
  }

  dimension: total_gp_revenue_lc {
    type: number
      group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.total_gp_revenue_lc ;;
    description: "Revenue revenue_category = 'Global payroll' realized by deel, in LC          "
  }

  dimension: total_gp_revenue_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.total_gp_revenue_usd ;;
    description: "Revenue revenue_category = 'Global payroll' realized by deel, in USD"
  }

  dimension: amount_diff_lc {
    type: number
      group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.other_diff_lc ;;
    description: "Difference between revenue amount (lc) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount"
  }

  dimension: amount_diff_usd {
    type: number
    group_label: " USD"
    value_format_name: usd
    sql: ${TABLE}.other_diff_usd ;;
    description: "Difference between revenue amount (USD) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount          "
  }

  dimension: is_amount_lc_consistent {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_amount_lc_consistent ;;
    description: "Booelan, true if abs(amount_diff) < 1"
  }

  dimension: is_amount_usd_consistent {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_amount_usd_consistent ;;
    description: "Booelan, true if abs(amount_diff_usd) < 1"
  }

  dimension: is_contractor_balances_invoice {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_contractor_balances_invoice ;;
    description: "Boolean, true if invoice is from contract_aggregation = 'ic' and invoice is in fact_transaction"
  }

  dimension_group: issued_at {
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

  dimension_group: paid_at {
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

#}

}

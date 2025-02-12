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
## Created date:02/11/25;;
## Updated date:02/11/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    primary_key: yes
    label: "Invoice ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.invoice_id ;;
    description: "Id of the invoice"
  }

  dimension: contract_id {
    label: "Contract ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "References public.contract.id"
  }

  dimension: contractor_profile_id {
    label: "Contractor Profile ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.contractor_profile_id ;;
    description: "References public.profile.id for contractor profile type"
  }

  dimension: organization_id {
    label: "Organization ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "References public.organization.id.
When invoice's org is null, uses the root invoice org or the invoice team org or the root invoice team org."
  }

  dimension: parent_invoice_id {
    label: "Parent Invoice ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.parent_invoice_id ;;
    description: "When not null, this is the root invoice when part of a mass-payment invoice.

Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)

See the definition for is_parent_invoice for more information."
  }

  dimension: adjusted_parent_invoice_id {
    label: "Adjusted Parent Invoice ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.adjusted_parent_invoice_id ;;
    description: "Child invoices with payment_method = 'internal' have 2 parent invoices: the 'normal' parent_invoice and the msa parent invoice (shield_parent_invoice_id)
When aggregating shield invoices, we should almost always use the shield_parent_invoice_id.
The adjusted_shield_parent_invoice_id will use the shield_parent_invoice_id for internal invoices and the parent_invoice_id for the rest.          "
  }

  dimension: contractor_tx_id {
    label: "Contractor Tx ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.contractor_tx_id ;;
    description: "Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id"
  }

  dimension: shield_child_invoice_id {
    label: "Shield Child Invoice ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.shield_child_invoice_id ;;
    description: "invoice_id of shield child invoice linked through shield_msa_invoice_id (fact_invoices) OR shield_source_contract_id (hourly_report)"
  }

  dimension: shield_parent_invoice_id {
    label: "Shield Parent Invoice ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.shield_parent_invoice_id ;;
    description: "parent_invoice_id of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)"
  }

  dimension: shield_contract_id {
    label: "Shield Contract ID"
    group_label: " IDs"
    type: string
    sql: ${TABLE}.shield_contract_id ;;
    description: "Contract_id of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)"
  }

  dimension: status {
    label: "Status"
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
    label: "Currency"
    type: string
    sql: ${TABLE}.currency ;;
    description: "currency to use for invoice (contract currency)"
  }

  dimension: payment_currency {
    label: "Payment Currency"
    type: string
    sql: ${TABLE}.payment_currency ;;
    description: "currency to use for receipts (client paid)"
  }

  dimension: payment_method {
    label: "Payment Method"
    type: string
    sql: ${TABLE}.payment_method ;;
    description: "method used to pay for this invoice"
  }

  dimension: type {
    label: "Type"
    type: string
    sql: ${TABLE}.type ;;
    description: "Invoice type               "
  }

  dimension: shield_payment_method {
    label: "Shield Payment Method"
    type: string
    sql: ${TABLE}.shield_payment_method ;;
    description: "Payment method of shield child invoice linked through shield_msa_invoice_id OR shield_source_contract_id (hourly_report)"
  }

  dimension: provider {
    label: "Provider"
    type: string
    sql: ${TABLE}.provider ;;
    description: "Shows the provider name"
  }

  dimension: contract_aggregation {
    label: "Contract Aggregation"
    type: string
    sql: ${TABLE}.contract_aggregation ;;
    description: "EOR, GP or IC. Logic copied from revenue looker dashboard"
  }

  dimension: amount {
    label: "Amount"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount ;;
    description: "subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes"
  }

  dimension: amount_usd {
    label: "Amount USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount_usd ;;
    description: "Invoice amount in USD"
  }

  dimension: payment_amount {
    label: "Payment Amount"
    group_label: " Local Currency"
    type: number
    sql: ${TABLE}.payment_amount ;;
    description: "payment amount in the payment currency"
  }

  dimension: payment_amount_usd {
    label: "Payment Amount USD"
    group_label: " USD"
    value_format_name: decimal_2
    sql: ${TABLE}.payment_amount_usd ;;
    description: "Invoice payment amount in USD"
  }

  dimension: exchange_fees {
    label: "Exchange Fees"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.exchange_fees ;;
    description: "exchange fee determined by invoice and payment currencies"
  }

  dimension: fx_rate {
    label: "Fx Rate"
    group_label: " Rates"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.fx_rate ;;
    description: "FX rate used for invoice amount"
  }

  dimension: fx_rate_payment {
    label: "Fx Rate Payment"
    group_label: " Rates"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.fx_rate_payment ;;
    description: "FX rate used for invoice payment amount"
  }

  dimension: adjustment_vat_parent_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.adjustment_vat_parent_lc ;;
    description: "VAT amount, not in the invoice amount, from the invoice.adjustment"
  }

  dimension: adjustment_vat_child_lc {
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.adjustment_vat_child_lc ;;
    description: "VAT amount, already considered in the invoice amount
For invoices.type = 'EOR_MANAGEMENT_FEE' line item"
  }

  dimension: employee_funding_lc {
    label: "Employee Funding Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.employee_funding_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')"
  }

  dimension: employee_funding_usd {
    label: "Employee Funding USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.employee_funding_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement')"
  }

  dimension: salary_lc {
    label: "Salary Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.salary_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('work')"
  }

  dimension: salary_usd {
    label: "Salary USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.salary_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('work')"
  }

  dimension: employer_cost_lc {
    label: "Employer Cost Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.employer_cost_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')"
  }

  dimension: employer_cost_usd {
    label: "Employer Cost USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.employer_cost_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('employer_cost', 'pension', 'signing_bonus_employer_cost')"
  }

  dimension: deposit_lc {
    label: "Deposit Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deposit_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('gp_deposit', 'deposit')"
  }

  dimension: deposit_usd {
    label: "Deposit USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deposit_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('gp_deposit', 'deposit')"
  }

  dimension: to_contractor_balance_lc {
    label: "To Contractor Balance Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.to_contractor_balance_lc ;;
    description: "Amount LC sent to the contractors balance"
  }

  dimension: to_contractor_balance_usd {
    label: "To Contractor Balance USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.to_contractor_balance_usd ;;
    description: "Amount USD sent to the contractors balance"
  }

  dimension: others_lc {
    label: "Others Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.others_lc ;;
    description: "Total (LC) from invoice hourly report, all types not categorized"
  }

  dimension: others_usd {
    label: "Others USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.others_usd ;;
    description: "Total (USD) from invoice hourly report, all types not categorized          "
  }

  dimension: peo_amount_lc {
    label: "Peo Amount Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.peo_amount_lc ;;
    description: "Invoice amount (LC) when invoice.type = 'PEO'"
  }

  dimension: peo_amount_usd {
    label: "Peo Amount USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.peo_amount_usd ;;
    description: "Invoice amount (USD) when invoice.type = 'PEO'          "
  }

  dimension: prepaid_funding_amount_lc {
    label: "Prepaid Funding Amount Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.prepaid_funding_amount_lc ;;
    description: "Invoice amount (LC) when invoice.type = 'PREPAID_BILLING_FUNDING_STATEMENT'"
  }

  dimension: prepaid_funding_amount_usd {
    label: "Prepaid Funding Amount USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.prepaid_funding_amount_usd ;;
    description: "Invoice amount (USD) when invoice.type = 'PREPAID_BILLING_FUNDING_STATEMENT'                    "
  }

  dimension: pass_through_expense_amount_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.pass_through_expense_amount_lc ;;
    description: "Invoice Amount (LC) for invoice_line_item.type = ‘OFFICE_SOLUTION_COST’
These are invoices where Deel pays a client cost without generating any additional revenue."
  }

  dimension: pass_through_expense_amount_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.pass_through_expense_amount_usd ;;
    description: "Invoice Amount (USD) for invoice_line_item.type = ‘OFFICE_SOLUTION_COST’
These are invoices where Deel pays a client cost without generating any additional revenue."
  }

  dimension: deferred_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.deferred_revenue_lc ;;
    description: "Deferred revenue refers to invoice hourly report amounts that has not yet been recognized in the revenue tables but will be recorded in the upcoming months.
It is already included in the invoice and its recognition is spread over time. All deferred revenue follows a 12-month recognition window, where each month 1/12 of the revenue is recognized"
  }

  dimension: deferred_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.deferred_revenue_usd ;;
    description: "Deferred revenue refers to invoice hourly report amounts that has not yet been recognized in the revenue tables but will be recorded in the upcoming months.
It is already included in the invoice and its recognition is spread over time. All deferred revenue follows a 12-month recognition window, where each month 1/12 of the revenue is recognized"
  }

  dimension: refunded_revenue_lc {
    label: "Refunded Revenue Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.refunded_revenue_lc ;;
    description: "The invoice amount when status = 'refunded' and
(1) i.contract_id < 0 and i.contract_id != -229 (usually negative contracts are for revenue, the -229 is an exception)
or (2) type in ('SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'GLOBAL_PAYROLL_FEES', 'MOBILITY_OFFCYCLE', 'US_PAYROLL_FEE')"
  }

  dimension: refunded_revenue_usd {
    label: "Refunded Revenue USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.refunded_revenue_usd ;;
    description: "The invoice amount_usd when status = 'refunded' and
 (1) i.contract_id < 0 and i.contract_id != -229 (usually negative contracts are for revenue, the -229 is an exception)
or (2) type in ('SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'GLOBAL_PAYROLL_FEES', 'MOBILITY_OFFCYCLE', 'US_PAYROLL_FEE')"
  }

  dimension: manual_invoices_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.manual_invoices_revenue_lc ;;
    description: "Revenue from invoices that were uploaded manually in fact_revenues, without the invoice_id. For these invoices we'll allocate the full invoice amount to manual_invoices_revenue"
  }

  dimension: manual_invoices_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.manual_invoices_revenue_usd ;;
    description: "Revenue from invoices that were uploaded manually in fact_revenues, without the invoice_id. For these invoices we'll allocate the full invoice amount to manual_invoices_revenue"
  }

  dimension: outstanding_balance_lc {
    label: "Outstanding Balance Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.outstanding_balance_lc ;;
    description: "Invoice amount (LC) when invoice.contract_id = -217"
  }

  dimension: outstanding_balance_usd {
    label: "Outstanding Balance USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.outstanding_balance_usd ;;
    description: "Invoice amount (USD) when invoice.contract_id = -217 "
  }

  dimension: prepaid_funding_statement_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.prepaid_funding_statement_lc ;;
    description: "Invoice amount (LC) when invoice.contract_id = -251"
  }

  dimension: prepaid_funding_statement_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.prepaid_funding_statement_usd ;;
    description: "Invoice amount (USD) when invoice.contract_id = -251           "
  }

  dimension: deel_shield_fee_lc {
    label: "Deel Shield Fee Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deel_shield_fee_lc ;;
    description: "Deel shield fee, Revenue stream id ('5') realized by deel, in LC"
  }

  dimension: deel_shield_fee_usd {
    label: "Deel Shield Fee USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.deel_shield_fee_usd ;;
    description: "Deel shield fee, Revenue stream id ('5') realized by deel, in USD          "
  }

  dimension: deel_shield_extra_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.deel_shield_extra_fee_lc ;;
    description: "For the old shield invoices (with parent_invoice_id), in some cases the shield management_fee from the hourly report is charged in a different invoice.
This is the amount in LC corresponding to the amount being charged extra."
  }

  dimension: deel_shield_extra_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.deel_shield_extra_fee_usd ;;
    description: "For the old shield invoices (with parent_invoice_id), in some cases the shield management_fee from the hourly report is charged in a different invoice.
This is the amount in USD corresponding to the amount being charged extra.    "
  }

  dimension: late_payment_fee_lc {
    label: "Late Payment Fee Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.late_payment_fee_lc ;;
    description: "Revenue stream id ('17') realized by deel, in LC"
  }

  dimension: late_payment_fee_usd {
    label: "Late Payment Fee USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.late_payment_fee_usd ;;
    description: "Revenue stream id ('17') realized by deel, in USD  "
  }

  dimension: netx_service_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.netx_service_fee_lc ;;
    description: "Revenue stream id ('112') realized by deel, in USD"
  }

  dimension: netx_service_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.netx_service_fee_usd ;;
    description: "Revenue stream id ('112') realized by deel, in USD            "
  }

  dimension: contractor_saas_fees_revenue_lc {
    label: "Contractor Saas Fees Revenue Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.contractor_saas_fees_revenue_lc ;;
    description: "Revenue stream id ('28') realized by deel, in LC"
  }

  dimension: contractor_saas_fees_revenue_usd {
    label: "Contractor Saas Fees Revenue USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.contractor_saas_fees_revenue_usd ;;
    description: "Revenue stream id ('28') realized by deel, in USD"
  }

  dimension: contractor_service_fees_revenue_lc {
    label: "Contractor Service Fees Revenue Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.contractor_service_fees_revenue_lc ;;
    description: "Revenue stream id ('29') realized by deel, in LC"
  }

  dimension: contractor_service_fees_revenue_usd {
    label: "Contractor Service Fees Revenue USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.contractor_service_fees_revenue_usd ;;
    description: "Revenue stream id ('29') realized by deel, in USD              "
  }

  dimension: other_contractor_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.other_contractor_revenue_lc ;;
    description: "Revenue stream id (134, 139) realized by deel, in LC"
  }

  dimension: other_contractor_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.other_contractor_revenue_usd ;;
    description: "Revenue stream id (134, 139) realized by deel, in USD                        "
  }

  dimension: eor_management_fee_lc {
    label: "Eor Management Fee Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.eor_management_fee_lc ;;
    description: "Revenue stream id ('9') realized by deel, in LC"
  }

  dimension: eor_management_fee_usd {
    label: "Eor Management Fee USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.eor_management_fee_usd ;;
    description: "Revenue stream id ('9') realized by deel, in USD"
  }

  dimension: eor_benefits_admin_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.eor_benefits_admin_lc ;;
    description: "Revenue stream id ('10') realized by deel, in LC"
  }

  dimension: eor_benefits_admin_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.eor_benefits_admin_usd ;;
    description: "Revenue stream id ('10') realized by deel, in USD"
  }

  dimension: eor_benefits_share_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.eor_benefits_share_lc ;;
    description: "Revenue stream id ('41') realized by deel, in LC"
  }

  dimension: eor_benefits_share_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.eor_benefits_share_usd ;;
    description: "Revenue stream id ('41') realized by deel, in USD"
  }

  dimension: eor_offboarding_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.eor_offboarding_fee_lc ;;
    description: "Revenue stream id ('57') realized by deel, in LC"
  }

  dimension: eor_offboarding_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.eor_offboarding_fee_usd ;;
    description: "Revenue stream id ('57') realized by deel, in USD          "
  }

  dimension: eor_partner_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.eor_partner_fee_lc ;;
    description: "When eor_type = 'Partner', there's a revenue share between deel and the partner.
This is not considered deel's revenue, but it's considered in the invoice amount.
The formula to calculate this is following: eor_management_fee_lc * (1 - eor_management_commission) / (eor_management_commission)"
  }

  dimension: eor_partner_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.eor_partner_fee_usd ;;
    description: "When eor_type = 'Partner', there's a revenue share between deel and the partner.
This is not considered deel's revenue, but it's considered in the invoice amount.
The formula to calculate this is following: eor_management_fee_usd * (1 - eor_management_commission) / (eor_management_commission)"
  }

  dimension: eor_exclusivity_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.eor_exclusivity_fee_lc ;;
    description: "exclusive contracts will not get management fee revenue on them until the exclusivity ends.
This is why the management fee of invoices issued within the exclusivity period will not be in dbt_revenue.
The eor_exclusivity_fee_lc is the management_fee in lc from the invoice hourly report"
  }

  dimension: eor_exclusivity_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.eor_exclusivity_fee_usd ;;
    description: "exclusive contracts will not get management fee revenue on them until the exclusivity ends.
This is why the management fee of invoices issued within the exclusivity period will not be in dbt_revenue.
The eor_exclusivity_fee_lc is the management_fee in USD from the invoice hourly report                    "
  }

  dimension: other_eor_revenue_lc {
    label: "Other Eor Revenue Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.other_eor_revenue_lc ;;
    description: "Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in LC"
  }

  dimension: other_eor_revenue_usd {
    label: "Other Eor Revenue USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.other_eor_revenue_usd ;;
    description: "Revenue revenue_category = 'EOR' -  eor_management_fee (9) realized by deel, in USD"
  }

  dimension: eor_immigration_services_lc {
    label: "Eor Immigration Services Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.eor_immigration_services_lc ;;
    description: "Revenue stream id ('38') realized by deel, in LC"
  }

  dimension: eor_immigration_services_usd {
    label: "Eor Immigration Services USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.eor_immigration_services_usd ;;
    description: "Revenue stream id ('38') realized by deel, in USD"
  }

  dimension: total_gp_revenue_lc {
    label: "Total Gp Revenue Lc"
    group_label: " Local Currency"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.total_gp_revenue_lc ;;
    description: "Revenue revenue_category = 'Global payroll' realized by deel, in LC          "
  }

  dimension: total_gp_revenue_usd {
    label: "Total Gp Revenue USD"
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.total_gp_revenue_usd ;;
    description: "Revenue revenue_category = 'Global payroll' realized by deel, in USD"
  }

  dimension: us_payroll_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.us_payroll_fee_lc ;;
    description: "Revenue revenue_category = 'US Payroll' realized by deel, in LC"
  }

  dimension: us_payroll_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.us_payroll_fee_usd ;;
    description: "Revenue revenue_category = 'US Payroll' realized by deel, in USD"
  }

  dimension: mobility_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.mobility_fee_lc ;;
    description: "Revenue revenue_category = 'Mobility' realized by deel, in LC"
  }

  dimension: mobility_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"

    sql: ${TABLE}.mobility_fee_usd ;;
    description: "Revenue revenue_category = 'Mobility' realized by deel, in USD"
  }

  dimension: peo_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.peo_fee_lc ;;
    description: "Revenue revenue_category = 'PEO Revenues' realized by deel, in LC"
  }

  dimension: peo_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.peo_fee_usd ;;
    description: "Revenue revenue_category = 'PEO Revenues' realized by deel, in USD"
  }

  dimension: travel_insurance_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.travel_insurance_revenue_lc ;;
    description: "Revenue revenue_category = 'TravelInsurance' (stream_id 67 and 71) realized by deel, in LC"
  }

  dimension: travel_insurance_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.travel_insurance_revenue_usd ;;
    description: "Revenue revenue_category = 'TravelInsurance' (stream_id 67 and 71) realized by deel, in USD"
  }

  dimension: wework_access_fee_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.wework_access_fee_revenue_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('WeWork Access Fee')"
  }

  dimension: wework_access_fee_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.wework_access_fee_revenue_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('WeWork Access Fee')          "
  }

  dimension: hofy_equipment_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.hofy_equipment_revenue_lc ;;
    description: ""
  }

  dimension: hofy_equipment_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.hofy_equipment_revenue_usd ;;
    description: ""
  }

  dimension: premium_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.premium_revenue_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('Premium') contractor SaaS subscription"
  }

  dimension: premium_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.premium_revenue_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('Premium') contractor SaaS subscription"
  }

  dimension: backgroup_checks_revenue_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.backgroup_checks_revenue_lc ;;
    description: "Total (LC) from invoice hourly report, types in ('Background Checks Fee')"
  }

  dimension: backgroup_checks_revenue_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.backgroup_checks_revenue_usd ;;
    description: "Total (USD) from invoice hourly report, types in ('Background Checks Fee')"
  }

  dimension: eor_mass_termination_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.eor_mass_termination_fee_lc ;;
    description: ""
  }

  dimension: eor_mass_termination_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.eor_mass_termination_fee_usd ;;
    description: ""
  }

  dimension: global_hr_consulting_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.global_hr_consulting_fee_lc ;;
    description: ""
  }

  dimension: global_hr_consulting_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.global_hr_consulting_fee_usd ;;
    description: ""
  }

  dimension: equity_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.equity_fee_lc ;;
    description: ""
  }

  dimension: equity_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.equity_fee_usd ;;
    description: ""
  }

  dimension: deel_engage_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.deel_engage_fee_lc ;;
    description: ""
  }

  dimension: deel_engage_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.deel_engage_fee_usd ;;
    description: ""
  }

  dimension: consulting_services_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.consulting_services_fee_lc ;;
    description: ""
  }

  dimension: consulting_services_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.consulting_services_fee_usd ;;
    description: ""
  }

  dimension: custom_domain_dpa_equipment_fee_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.custom_domain_dpa_equipment_fee_lc ;;
    description: ""
  }

  dimension: custom_domain_dpa_equipment_fee_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.custom_domain_dpa_equipment_fee_usd ;;
    description: ""
  }

  dimension: unallocated_diff_lc {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    sql: ${TABLE}.unallocated_diff_lc ;;
    description: "Difference between revenue amount (lc) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount"
  }

  dimension: unallocated_diff_usd {
    type: number
    value_format_name: decimal_2
    group_label: " USD"
    sql: ${TABLE}.unallocated_diff_usd ;;
    description: "Difference between revenue amount (USD) and invoice amount. If invoice has hourly report fees, the difference will be calculated using the hourly report amount          "
  }

  dimension: is_amount_lc_consistent {
    label: "Is Amount Lc Consistent"
    group_label: " Boolean"
    type: yesno
    sql: ${TABLE}.is_amount_lc_consistent ;;
    description: "Booelan, true if abs(amount_diff) < 1"
  }

  dimension: is_amount_usd_consistent {
    label: "Is Amount USD Consistent"
    group_label: " Boolean"
    type: yesno
    sql: ${TABLE}.is_amount_usd_consistent ;;
    description: "Booelan, true if abs(amount_diff_usd) < 1"
  }

  dimension: is_contractor_balances_invoice {
    label: "Is Contractor Balances Invoice"
    group_label: " Boolean"
    type: yesno
    sql: ${TABLE}.is_contractor_balances_invoice ;;
    description: "Boolean, true if invoice is from contract_aggregation = 'ic' and invoice is in fact_transaction"
  }

  dimension: is_eor_contract_partner {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_eor_contract_partner ;;
    description: "When eor_type = 'Partner' there's a revenue share between deel and the partner.          "
  }

  dimension_group: issued {
    group_label: "Issued At"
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
    group_label: "Paid At"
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
    description: "Timestamp when:
a) If payment_method_type = pull, then Deel initiated payment or
b) If payment_method_type = push, then the client finished payment flow
To see when the payment landed in the Deel account, you should use money_received_at."
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}._fivetran_synced ;;
    description: "Timestamp of when the record was synced via Fivetran, from base_invoices          "
  }

#}

}

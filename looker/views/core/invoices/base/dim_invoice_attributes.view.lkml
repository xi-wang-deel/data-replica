view: dim_invoice_attributes {
  sql_table_name:
   -- if dev -- dev_analytics.core.dim_invoice_attributes
   -- if prod -- analytics.core.dim_invoice_attributes
   ;;

## Owner:'Carlos Lopez' ;;
## Created date: 01/29/25;;
## Updated date: 01/29/25;;
## Description: 'This view holds invoice attributes that are relevant for invoices. A join is needed whenever we want to use any of these attributes';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.invoice_id ;;
    primary_key:  yes
    description: "Primary key"
  }

  dimension: organization_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "ID of the related org to the invoice"
  }

  dimension: contract_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "References public.contract.id"
  }

  dimension: transformed_contract_oid {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.transformed_contract_oid ;;
    description: "Transformed contract oid from Deel fees"
  }

  dimension: transformed_contractor_profile_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.transformed_contractor_profile_id ;;
    description: "Contract internal contractor profile id or invoice contractor profile id."
  }

  dimension: transformed_client_profile_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.transformed_client_profile_id ;;
    description: "Contract internal client profile id or invoice (client) profile id"
  }

  dimension: saas_fees_contract_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.saas_fees_contract_id ;;
    description: "The correct contract ID for SaaS fees, as they still set to be -207 and -208 originally."
  }

  dimension: invoice_contract_type {
    type: string
    sql: ${TABLE}.invoice_contract_type ;;
    description: "Contract type attached to invoice, based on contract contract type data"
  }

  dimension: internal_invoice_contract_type {
    type: string
    sql: ${TABLE}.internal_invoice_contract_type ;;
    description: "Contract type attached to invoice, based on contract type of internal data"
  }

  dimension: final_invoice_contract_type {
    type: string
    sql: ${TABLE}.final_invoice_contract_type ;;
    description: "Logic based on criteria for invoice_contract_type and internal_invoice_contract_type"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary product code of the invoice, based on the contract types data generated in this same model"
  }

  dimension: product_category {
    type: string
    sql: ${TABLE}.product_category ;;
    description: "Type of the product"
  }

  dimension: invoice_category {
    type: string
    sql: ${TABLE}.invoice_category ;;
    description: "Category of the invoice"
  }

  dimension: payment_method_custom {
    type: string
    sql: ${TABLE}.payment_method_custom ;;
    description: "Payment method concatenating the type and vendor of payment methods whenever it's ach, to identify if vendor is alviere or stripe."
  }

  dimension: pro_rata {
    type: number
    sql: ${TABLE}.pro_rata ;;
    description: "Sum of pro rata type invoice line items"
    value_format: "0.##"
  }

  dimension: pro_rata_percentage {
    type: number
    sql: ${TABLE}.pro_rata_percentage ;;
    description: "Invoice amount divided by the sum of invoice amount plus abs(pro_rata)"
    value_format: "0.00%"
  }

  dimension: early_payout_fee {
    type: number
    sql: ${TABLE}.early_payout_fee ;;
    description: "Early payout fee from transaction associated with invoice"
    value_format: "0.##"
  }

  dimension: is_eor_invoice {
    type: yesno
    sql: ${TABLE}.is_eor_invoice ;;
    description: "Whether or not the invoice is an EOR-related invoice"
  }

  dimension: is_management_fee {
    type: yesno
    sql: ${TABLE}.is_management_fee ;;
    description: "Whether or not the invoice contains a (EOR) management fee line item"
  }

  dimension: is_alviere_transaction {
    type: yesno
    sql: ${TABLE}.is_alviere_transaction ;;
    description: "Flags if the payment statement is paid through a transaction using alviere"
  }

  dimension: client_balance_transactions_amount {
    type: number
    value_format: "$0.00"
    sql: ${TABLE}."CLIENT_BALANCE_TRANSACTIONS_AMOUNT" ;;
    description: "The amount of invoice paid using client balance"
  }

  dimension: days_since_due_date {
    type: number
    sql: ${TABLE}."DAYS_SINCE_DUE_DATE" ;;
    description: "Overdue limit for pending invoices"
    value_format: "0"
  }

  dimension: days_paid_before_due {
    description: "Days between the first_due_time and:
    * for pull methods —> paid_time
    * for push methods —> money_received_time"
    type: number
    sql: ${TABLE}."DAYS_PAID_BEFORE_DUE" ;;
    value_format: "0"
  }

  dimension: is_paid_with_correct_amount {
    group_label: "»Parent invoice dimensions"
    type: yesno
    sql: ${TABLE}."IS_PAID_WITH_CORRECT_AMOUNT" ;;
    description: "Invoice paid with correct amount (actual_amount_paid is null)"
  }

  dimension: is_perfectly_paid_parent_invoice {
    group_label: "»Parent invoice dimensions"
    type: yesno
    sql: ${TABLE}."IS_PERFECTLY_PAID_PARENT_INVOICE" ;;
    description: "Perfectly paid parent invoice = automated (automation_rule_id > 0 or -202), paid on time (money received at < due_date) and with correct amount (actual_amount_paid is null)"
  }

  dimension: has_management_fee {
    type: yesno
    group_label: "Fields for EOR Invoice Error Reporting"
    description: "Boolean for if Invoice has a Management Fee line item"
    sql: ${TABLE}."IS_MANAGEMENT_FEE" ;;
  }

  dimension: has_payment_adjustment {
    type: yesno
    description: "Boolean for if an invoice has a payment adjustment"
    sql: ${TABLE}."HAS_PAYMENT_ADJUSTMENT" ;;
  }

  dimension: is_contract_shielded {
    type: yesno
    sql: ${TABLE}.is_contract_shielded;;
    description: "True if contract is shielded"
  }

  dimension: invoice_transactions_amount {
    type: number
    group_label: "»Parent invoice dimensions"
    sql: ${TABLE}."INVOICE_TRANSACTIONS_AMOUNT" ;;
    description: "The sum of pay-in transaction associated with the invoice"
  }

  dimension: has_corresponding_transactions {
    group_label: "»Parent invoice dimensions"
    type: yesno
    sql: ${invoice_transactions_amount} is not null ;;
    description: "True if invoice has corresponding pay in transaction(s)"
  }

  dimension: payload_type {
    type: string
    sql: ${TABLE}."PAYLOAD_TYPE" ;;
    description: "Payload type for failed/cancelled payment statements"
  }

  dimension: payload_action {
    type: string
    sql: ${TABLE}."PAYLOAD_ACTION" ;;
    description: "Payload type for failed/cancelled payment statements"
  }

  dimension: failure_reason_code {
    type: string
    sql: ${TABLE}."FAILURE_REASON_CODE" ;;
    description: "Failure reason code type for failed/cancelled payment statements"
  }

  dimension: failure_description {
    type: string
    sql: ${TABLE}."FAILURE_DESCRIPTION" ;;
    description: "Failure description type for failed/cancelled payment statements"
  }

  dimension: receivable_status {
    type: string
    sql: ${TABLE}."RECEIVABLE_STATUS" ;;
    description: "So-called receivable status, based on contract type attached to invoice and initial_receivable_status

            Real invoice status (pending / processing / overdue) that matches what client sees in the platform"
  }

  dimension: product_categories {
    type: string
    sql: ${TABLE}."PRODUCT_CATEGORIES" ;;
    description: "Extra product categorization per invoice in order to use for payout status"
  }

  dimension: payout_status {
    type: string
    sql: ${TABLE}."PAYOUT_STATUS" ;;
    description: "Payout status of the invoice, based on product category"
  }

  dimension: invoice_categories {
    type: string
    sql: ${TABLE}."INVOICE_CATEGORIES" ;;
    description: "Extra categorization for invoices with custom logic, using the invoice category field, contract id, custom_contract_type and product_category_custom"
  }

    dimension: prepaid_billing_credits_amount_usd {
    type: string
    sql: ${TABLE}."PREPAID_BILLING_CREDITS_AMOUNT_USD" ;;
    description: "Prepaid billing credits used in the invoice, from hourly reports"
  }

    dimension: billing_type {
    type: string
    sql: ${TABLE}.billing_type ;;
    description: "Cycle means several inputs will be sent over time for the same invoice, one off is a offcycle fee invoice usually issued right after submission."
  }

  dimension: billing_service_scope {
    type: string
    sql: ${TABLE}.billing_service_scope ;;
    description: "Name of settings scope."
  }

  dimension: is_issued_via_billing_service {
    type: yesno
    sql: ${TABLE}.is_issued_via_billing_service ;;
    description: "True if invoice is issued via billing service."
  }

  dimension: is_ic_auto_approved {
    type: yesno
    sql: ${TABLE}.is_ic_auto_approved ;;
    description: "True if the one of the ic hourly reports that are assoicated with this invoice is auto approved."
  }

  dimension: days_received_before_estimated {
  type: number
  sql: ${TABLE}.days_received_before_estimated ;;
  description: "Number of days between the estimated settlement timestamp and the actual money received for the payment."
  value_format: "0"
  }

  dimension_group: estimated_settlement {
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
    sql: ${TABLE}.estimated_settlement_at ;;
  description: "Estimated timestamp when the payment for this invoice is expected to be received."
  }

  dimension: credit_balance_type {
    type: yesno
    sql: ${TABLE}.credit_balance_type ;;
    description: "Type of credit: DBC or PBC."
  }

  dimension: credit_source {
    type: yesno
    sql: ${TABLE}.credit_source ;;
    description: "Source of the match to invoices, shows what kind of invoice model it matches to. For PBCs (fee balance transactions), this is the type itself, because the table already maps the balance to an invoice.."
  }

  dimension: credits_amount_usd {
    type: yesno
    sql: ${TABLE}.credits_amount_usd ;;
    description: "Total amount of credits used in the invoice."
  }

  dimension: invoice_credit_amount_dif {
    type: yesno
    sql: ${TABLE}.invoice_credit_amount_dif ;;
    description: "Difference in amount between the credits used in the invoice and the invoice amount."
  }

  dimension: is_fully_paid_with_credits {
    type: yesno
    sql: ${TABLE}.is_fully_paid_with_credits ;;
    description: "Flags if an invoice is fully paid with credits."
  }

  dimension: is_partially_paid_with_credits {
    type: yesno
    sql: ${TABLE}.is_partially_paid_with_credits ;;
    description: "Flags if an invoice is partially paid with credits."
  }

  dimension: original_invoice_amount_usd {
    type: number
    label: "Original Invoice Amount (USD)"
    description: "The original invoice amount in US Dollars."
    value_format_name: usd  // Formats the number as $1,234.56
    sql: ${TABLE}.original_invoice_amount_usd ;;
  }

  dimension: original_invoice_amount_lc {
    type: number
    label: "Original Invoice Amount (Local Currency)"
    description: "The original invoice amount in the local currency."
    value_format: "#,##0.00" // Generic format for two decimal places.
    sql: ${TABLE}.original_invoice_amount_lc ;;
  }

  ##################
  #---MEASURES---#
  ##################

  measure: count {
    description: "Count of invoices"
    type: count
    drill_fields: [fact_invoices.detail*]
  }

  measure: count_saas_fee_invoice_contracts {
    description: "Distinct count of saas_fees_contract_id"
    type: count_distinct
    sql: ${saas_fees_contract_id} ;;
    filters: [saas_fees_contract_id: "-NULL"]
  }

  measure: count_with_corresponding_transactions {
    description: "Count of invoices that have corresponding pay-in transaction(s)"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [has_corresponding_transactions: "yes"]
    drill_fields: [fact_invoices.detail*]
  }

  measure: pct_with_corresponding_transactions_invoices {
    group_label: "»Parent invoice measures"
    type: number
    sql: DIV0(${count_with_corresponding_transactions}, ${count});;
    drill_fields: [fact_invoices.detail*]
    value_format_name: percent_1
    description: "% of parent invoices that have corresponding pay-in transaction(s)"
  }

  measure: count_exact_paid {
    description: "Count of invoices where actual_amount_paid is null"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [is_paid_with_correct_amount: "yes"]
    drill_fields: [fact_invoices.detail*]
  }

  measure: pct_with_correct_amount_invoices {
    group_label: "»Parent invoice measures"
    type: number
    sql: DIV0(${count_exact_paid}, ${count});;
    drill_fields: [fact_invoices.detail*]
    value_format_name: percent_1
    description: "% of paid parent invoices that paid with actual amount = payment amount"
  }


  measure: sum_early_payout_fee {
    description: "Sum of early_payout_fee"
    type: sum
    group_label: "Early Payout - measures"
    sql: ${early_payout_fee} ;;
  }

  measure: sum_prepaid_billing_credits_amount_usd {
    description: "Prepaid billing credits used in the invoice, from hourly reports"
    type: sum
    sql: ${prepaid_billing_credits_amount_usd} ;;
  }

#}

}

view: fact_invoices {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_INVOICES"
    ;;

  dimension: actual_amount_paid {
    description: "amount received in the payment currency"
    type: number
    value_format_name: id
    sql: ${TABLE}."ACTUAL_AMOUNT_PAID" ;;
  }

  dimension: adjustment {
    description: "extra amount adjustment"
    type: number
    sql: ${TABLE}."ADJUSTMENT" ;;
  }

  dimension: is_adjusted {
    description: "yes if the adjustment amount is not equal to zero"
    type: yesno
    sql: case when ${adjustment} <> 0.00 then true end ;;
  }

  dimension: amount {
    description: "Invoice amount in currency"
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_usd {
    description: "Invoice amount in USD"
    type: number
    value_format: "$0.00"
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: admin_dash_link {
    description: "Admin dashboard url link to invoice"
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: approval_required_reason {
    description: "reason that manual approval is required"
    type: string
    sql: ${TABLE}."APPROVAL_REQUIRED_REASON" ;;
  }

  dimension: automation_rule_id {
    description: "References public.automationrules.id"
    type: number
    sql: ${TABLE}."AUTOMATION_RULE_ID" ;;
  }

  dimension: autopay_rule_id {
    description: "Link to automation rule table"
    type: number
    sql: ${TABLE}."AUTOPAY_RULE_ID" ;;
  }

  dimension: beneficiary_details {
    description: "Details of the beneficiary"
    type: string
    sql: ${TABLE}."BENEFICIARY_DETAILS" ;;
  }

  dimension: cancellation_reason {
    description: "Reason for invoice cancellation"
    type: string
    sql: ${TABLE}."CANCELLATION_REASON" ;;
  }

  dimension_group: cancelled {
    description: "Timestamp when the invoice was cancelled"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CANCELLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: charge_back {
    description: "Timestamp of charge back"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CHARGE_BACK" AS TIMESTAMP_NTZ) ;;
  }

  dimension: client_profile_id {
    description: "Client profile ID"
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: contract_id {
    description: "ID of the contract"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contractor_profile_id {
    description: "References public.profile.id for contractor profile type"
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: contractor_tx_id {
    description: "Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id"
    type: number
    sql: ${TABLE}."CONTRACTOR_TX_ID" ;;
  }

  dimension_group: created {
    description: "Timestamp when the invoice record was created"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: created_date_category {
    description: "Category of the created timestamp. '30 days +' if created more than 30 days ago"
    type: string
    sql: case
          when datediff('day', ${created_date}, current_date()) > 30 then ' 30 days +'
          else to_char(${created_date}, 'yyyy-mm-dd')
      end ;;
  }

  dimension: currency {
    description: "currency to use for invoice (contract currency)"
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: currency_rates {
    description: "currency exchange rate when this invoice was created"
    type: string
    sql: ${TABLE}."CURRENCY_RATES" ;;
  }

  dimension: deel_fee {
    description: "fees to pay to deel (in USD)"
    type: number
    sql: ${TABLE}."DEEL_FEE" ;;
  }

  dimension: description {
    description: "Extra text description to show in list"
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: eor_team_id {
    description: "EOR Team ID"
    type: number
    sql: ${TABLE}."EOR_TEAM_ID" ;;
  }

  dimension: exchange_fee {
    description: "exchange fee determined by invoice and payment currencies"
    type: number
    sql: ${TABLE}."EXCHANGE_FEE" ;;
  }

  dimension: exchange_fees {
    description: "list of all payment exchange fees"
    type: string
    sql: ${TABLE}."EXCHANGE_FEES" ;;
  }

  dimension: external_transaction_id {
    description: "External payment system transaction id from stripe | paypal | wire transfer ref"
    type: string
    sql: ${TABLE}."EXTERNAL_TRANSACTION_ID" ;;
  }

  dimension: fee {
    description: "fee related to Invoice->payment_method, setting on pay for invoice (one of Invoice->paymentFees value)"
    type: number
    sql: ${TABLE}."FEE" ;;
  }

  dimension: filename {
    description: "filename of attachment"
    type: string
    sql: ${TABLE}."FILENAME" ;;
  }

  dimension: pdf_document_label {
    description: "The document label id that is displayed on the invoice PDF, in the format 'INV-XXXX-XXXXXX'"
    type: string
    sql: ${TABLE}."INVOICE_PDF_DOCUMENT_LABEL" ;;
  }

  dimension: po_number {
    label: "Purchase Order (PO)"
    description: "Purchase Order attached to the invoice, or PO number attached to the contract of the invoice, if the invoice PO does not exist"
    type: string
    sql: ${TABLE}."PO_NUMBER" ;;
  }

  dimension: gp_one_off_invoice_reason {
    label: "GP One Off Invoice Reason"
    description: "The reason for the invoice being a GP one-off invoice, if the invoice is a GP one-off invoice"
    type: string
    sql: ${TABLE}."GP_ONE_OFF_INVOICE_REASON" ;;
  }

  dimension_group: first_due {
    description: "First due date of the invoice"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    group_label: "Due dates"
    sql: CAST(${TABLE}."FIRST_DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_due {
    description: "Most recent due date of the invoice"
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
    group_label: "Due dates"
    sql: CAST(${TABLE}."LAST_DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: due_date {
    description: "timestamp when invoice is due"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    group_label: "Due dates"
    sql: CAST(${TABLE}."DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: fx_rate {
    description: "FX rate used for invoice amount"
    type: number
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: fx_rate_payment {
    description: "FX rate used for invoice payment amount"
    type: number
    sql: ${TABLE}."FX_RATE_PAYMENT" ;;
  }

  dimension: invoice_id {
    description: "Primary key"
    primary_key: yes
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: invoice_oid {
    description: "alphanumeric id (also used as slug name for invoice)"
    type: string
    sql: ${TABLE}."INVOICE_OID" ;;
  }

  dimension: is_early_paid {
    description: "if invoice was early paid to contractor"
    type: yesno
    sql: ${TABLE}."IS_EARLY_PAID" ;;
  }

  dimension: is_eor_invoice {
    description: "Whether or not the invoice is an EOR-related invoice"
    type: yesno
    sql: ${TABLE}."IS_EOR_INVOICE" ;;
  }

  dimension: is_paid_to_contractor {
    description: "true when money from invoice payment paid to contractor"
    type: yesno
    sql: ${TABLE}."IS_PAID_TO_CONTRACTOR" ;;
  }

  dimension: is_paid {
    description: "Whether or not the invoice is paid"
    type: yesno
    sql: ${TABLE}."IS_PAID" ;;
  }

  dimension: is_one_off_invoice {
    description: "Boolean field to identify when the invoice type is One-Off (YES value)"
    type: yesno
    sql: ${TABLE}."IS_ONE_OFF_INVOICE" ;;
  }

  dimension: is_gp_one_off_invoice {
    label: "Is GP One Off Invoice"
    description: "Boolean field to identify if the invoice is a GP one-off invoice (YES value)"
    type: yesno
    sql: ${TABLE}."IS_GP_ONE_OFF_INVOICE" ;;
  }

  dimension: is_parent_invoice {
    description: "Whether or not the invoice is considered a parent invoice. A parent invoice is an invoice whose contract ID is -223 or -200 (Engineering's definition) or -218 (refund statement, we add this contract id for analytics purposes)."
    type: yesno
    sql: ${TABLE}."IS_PARENT_INVOICE" ;;
  }

  dimension: is_written_off {
    description: "Boolean field to identify if the invoice is a write off (YES value)"
    type: yesno
    sql: ${TABLE}."IS_WRITTEN_OFF" ;;
  }

  dimension_group: issued {
    description: "Timestamp when the invoice was issued"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: money_received {
    description: "timestamp when we received actual payment"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MONEY_RECEIVED_AT" ;;
  }

  dimension_group: processed {
    description: "date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PROCESSED_AT" ;;
  }

  dimension_group: payment_processed {
    description: "timestamp when we moved the invoice to paid but it is possible that deel has not received the money yet"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PAYMENT_PROCESSED_AT" ;;
  }

  dimension: processed_dynamic_timeframe {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${processed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${processed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${processed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${processed_quarter}
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - processed."
  }

  dimension: payment_processed_dynamic_timeframe {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${payment_processed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${payment_processed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${payment_processed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${payment_processed_quarter}
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - payment_processed."
  }

  dimension: organization_id {
    description: "References public.organization.id"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: recipient_legal_entity_id {
    type: number
    sql: ${TABLE}."RECIPIENT_LEGAL_ENTITY_ID" ;;
    description: "Id on legal entity to which an invoice was issued."
  }

  dimension: sender_legal_entity_id {
    type: number
    sql: ${TABLE}."SENDER_LEGAL_ENTITY_ID" ;;
    description: "Id on legal entity that issued an invoice. When the invoice's sender legal entity id is null, uses the legal entity id of the EOR contract attached to the invoice."
  }

  dimension_group: paid {
    description: "timestamp when client paid"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PAID_AT" ;;
  }

  dimension: paid_dynamic_timeframe {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${paid_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${paid_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${paid_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${paid_quarter}
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - paid."
  }

  dimension: parent_invoice_id {
    description: "When not null, this is the root invoice when part of a mass-payment invoice."
    type: number
    sql: ${TABLE}."PARENT_INVOICE_ID" ;;
  }

  dimension: shield_msa_invoice_id {
    description: "Shield msa invoice id. References public.invoice.id."
    type: number
    sql: ${TABLE}."SHIELD_MSA_INVOICE_ID" ;;
  }

  dimension: payment_amount {
    description: "Invoice payment amount in the payment currency"
    type: number
    sql: ${TABLE}."PAYMENT_AMOUNT" ;;
  }

  dimension: payment_amount_usd {
    description: "Invoice payment amount in USD"
    type: number
    value_format: "$0.00"
    sql: ${TABLE}."PAYMENT_AMOUNT_USD" ;;
  }

  dimension: payment_currency {
    description: "currency to use for receipts (client paid)"
    type: string
    sql: ${TABLE}."PAYMENT_CURRENCY" ;;
  }

  dimension: payment_fees {
    description: "list of all related fees (deel, wire transfer etc)"
    type: string
    sql: ${TABLE}."PAYMENT_FEES" ;;
  }

  dimension: payment_method {
    description: "Payment method"
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: payment_method_fees {
    description: "Fees associated with payment method"
    type: string
    sql: ${TABLE}."PAYMENT_METHOD_FEES" ;;
  }

  dimension: payment_method_id {
    description: "Reference to `payment_method` table"
    type: number
    sql: ${TABLE}."PAYMENT_METHOD_ID" ;;
  }

  dimension_group: period_end {
    description: "End of the period"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PERIOD_END" ;;
  }

  dimension_group: period_start {
    description: "Start of the period"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PERIOD_START" ;;
  }

  dimension: reactivated_invoice_id {
    description: "id of new invoice created on reactivation"
    type: number
    sql: ${TABLE}."REACTIVATED_INVOICE_ID" ;;
  }

  dimension: ref {
    description: "external invoice reference"
    type: string
    sql: ${TABLE}."REF" ;;
  }

  dimension_group: released_by {
    description: "when the contractor money is released"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."RELEASED_BY_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: status {
    description: "Original status of the invoice in deel admin, won't match the client platform, so use receivable status for any reporting"
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: receivable_status {
    description: "Real invoice status (pending / processing / overdue) that matches what client sees in the platform"
    type: string
    sql: ${TABLE}."RECEIVABLE_STATUS" ;;
  }

  dimension: team_id {
    description: "References public.teams.id. When the invoice's team id is null, uses the team id from the root invoice."
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: terminate_contract_after_payment {
    description: "indicates whether to terminate contarct after payment or not"
    type: yesno
    sql: ${TABLE}."TERMINATE_CONTRACT_AFTER_PAYMENT" ;;
  }

  dimension: transaction_id {
    description: "Reference to transaction table (incoming transaction for client balance), public.transaction.id"
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: type {
    description: "Invoice type"
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
    description: "Timestamp when the invoice record was last updated"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: saas_fees_contract_id {
    description: "The correct contract ID for SaaS fees, as they still set to be -207 and -208 originally."
    type: string
    sql: ${TABLE}."SAAS_FEES_CONTRACT_ID" ;;
  }

  dimension: saas_fees_contract_type {
    description: "Contract type associated with SaaS fees, attached to the invoice"
    type: string
    sql: ${TABLE}."SAAS_FEES_CONTRACT_TYPE" ;;
  }

  dimension_group: saas_fee_service_report_period {
    description: "Reporting period for SaaS fee service report associated with the invoice"
    type: time
    timeframes: [
      month
    ]
    sql: ${TABLE}."SAAS_FEE_SERVICE_REPORT_PERIOD" ;;
  }

  ##################################
  # Hourly Report Pivoted Dimensions
  ##################################

  dimension: accrued_holiday {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ACCRUED_HOLIDAY" ;;
  }

  dimension: accrued_holiday_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ACCRUED_HOLIDAY_USD" ;;
  }

  dimension: additional_fee {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ADDITIONAL_FEE" ;;
  }

  dimension: additional_fee_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ADDITIONAL_FEE_USD" ;;
  }

  dimension: allowance {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ALLOWANCE" ;;
  }

  dimension: allowance_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."ALLOWANCE_USD" ;;
  }

  dimension: bonus {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."BONUS" ;;
  }

  dimension: bonus_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."BONUS_USD" ;;
  }

  dimension: commission {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."COMMISSION" ;;
  }

  dimension: commission_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."COMMISSION_USD" ;;
  }

  dimension: deduction {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."DEDUCTION" ;;
  }

  dimension: deduction_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."DEDUCTION_USD" ;;
  }

  dimension: deposit {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."DEPOSIT" ;;
  }

  dimension: deposit_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."DEPOSIT_USD" ;;
  }

  dimension: employer_cost {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."EMPLOYER_COST" ;;
  }

  dimension: employer_cost_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."EMPLOYER_COST_USD" ;;
  }

  dimension: expense {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."EXPENSE" ;;
  }

  dimension: expense_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."EXPENSE_USD" ;;
  }

  dimension: health_allowance {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_ALLOWANCE" ;;
  }

  dimension: health_allowance_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_ALLOWANCE_USD" ;;
  }

  dimension: health_benefit {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_BENEFIT" ;;
  }

  dimension: health_benefit_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_BENEFIT_USD" ;;
  }

  dimension: health_insurance_fee {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_INSURANCE_FEE" ;;
  }

  dimension: health_insurance_fee_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."HEALTH_INSURANCE_FEE_USD" ;;
  }

  dimension: management_fee {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."MANAGEMENT_FEE" ;;
  }

  dimension: management_fee_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
  }

  dimension: offcycle {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OFFCYCLE" ;;
  }

  dimension: offcycle_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OFFCYCLE_USD" ;;
  }

  dimension: other {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OTHER" ;;
  }

  dimension: other_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OTHER_USD" ;;
  }

  dimension: overtime {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OVERTIME" ;;
  }

  dimension: overtime_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."OVERTIME_USD" ;;
  }

  dimension: pension {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."PENSION" ;;
  }

  dimension: pension_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."PENSION_USD" ;;
  }

  dimension: pro_rata {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."PRO_RATA" ;;
  }

  dimension: pro_rata_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."PRO_RATA_USD" ;;
  }

  dimension: refund {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."REFUND" ;;
  }

  dimension: refund_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."REFUND_USD" ;;
  }

  dimension: refunded_invoice_type {
    type: string
    description: "Type of Invoice that was Refunded (shows up on Credit Note invoices)"
    sql: ${TABLE}."REFUNDED_INVOICE_TYPE" ;;
  }

  dimension: refunded_invoice_admin_dash_link {
    description: "Admin dashboard url link to the invoice that this invoice is a credit note/refund for"
    type: string
    sql: ${TABLE}."REFUNDED_INVOICE_ADMIN_DASH_LINK" ;;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: has_severance_accrual {
    type: yesno
    group_label: "Fields for EOR Invoice Error Reporting"
    description: "Boolean for if Invoice has a Severance Accrual line item"
    sql: ${TABLE}."IS_SEVERANCE_ACCRUAL" ;;
  }

  dimension: has_management_fee {
    type: yesno
    group_label: "Fields for EOR Invoice Error Reporting"
    description: "Boolean for if Invoice has a Management Fee line item"
    sql: ${TABLE}."IS_MANAGEMENT_FEE" ;;
  }

  dimension: severance_accrual_amount {
    type: number
    group_label: "Fields for EOR Invoice Error Reporting"
    description: "Numeric for the severance accrual amount on that invoice"
    sql: ${TABLE}."SEVERANCE_ACCRUAL_AMOUNT" ;;
  }

  dimension: management_fee_amount {
    type: number
    group_label: "Fields for EOR Invoice Error Reporting"
    description: "Numeric for the management fee amount on that invoice"
    sql: ${TABLE}."MANAGEMENT_FEE_AMOUNT" ;;
  }

  dimension: credit_reason {
    type: string
    description: "Text field for why the invoice was credited"
    sql: ${TABLE}."CREDIT_REASON" ;;
  }

  dimension: skipped_reason {
    type: string
    description: "Text field for why the invoice was skipped"
    sql: ${TABLE}."SKIPPED_REASON" ;;
  }

  dimension: admin_invoice_cycle_type {
    type: string
    description: "Type of Invoice Cycle as shows up on Contract Details - Payment Cycles modal in admin"
    sql: ${TABLE}."ADMIN_INVOICE_CYCLE_TYPE" ;;
  }

  dimension: severance {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SEVERANCE" ;;
  }

  dimension: severance_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SEVERANCE_USD" ;;
  }

  dimension: signing_bonus {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SIGNING_BONUS" ;;
  }

  dimension: signing_bonus_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SIGNING_BONUS_USD" ;;
  }

  dimension: signing_bonus_employer_cost {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SIGNING_BONUS_EMPLOYER_COST" ;;
  }

  dimension: signing_bonus_employer_cost_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SIGNING_BONUS_EMPLOYER_COST_USD" ;;
  }

  dimension: task {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."TASK" ;;
  }

  dimension: task_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."TASK_USD" ;;
  }

  dimension: vat {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."VAT" ;;
  }

  dimension: vat_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."VAT_USD" ;;
  }

  dimension: witholding_tax {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."WITHOLDING_TAX" ;;
  }

  dimension: witholding_tax_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."WITHOLDING_TAX_USD" ;;
  }

  dimension: work_salary {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."WORK" ;;
  }

  dimension: work_salary_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."WORK_USD" ;;
  }

  dimension: shield_service {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SHIELD_SERVICE" ;;
  }

  dimension: shield_service_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."SHIELD_SERVICE_USD" ;;
  }

  dimension: milestone {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."MILESTONE" ;;
  }

  dimension: milestone_usd {
    type: number
    group_label: "Hourly Report Breakdown by Type"
    sql: ${TABLE}."MILESTONE_USD" ;;
  }

  dimension: transformed_contract_oid {
    description: "Transformed contract oid from Deel fees"
    type: string
    sql: ${TABLE}."TRANSFORMED_CONTRACT_OID" ;;
  }

  dimension: transformed_client_profile_id {
    description: "Contract internal client profile id or invoice (client) profile id"
    type: string
    sql: ${TABLE}."TRANSFORMED_CLIENT_PROFILE_ID" ;;
  }

  dimension: transformed_contractor_profile_id {
    description: "Contract internal contractor profile id or invoice contractor profile id."
    type: string
    sql: ${TABLE}."TRANSFORMED_CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: outstanding_balance_payment_id {
    description: "Outstanding balance payment id from Deel fees"
    type: number
    sql: ${TABLE}."OUTSTANDING_BALANCE_PAYMENT_ID" ;;
  }

  dimension: current_overdue_category {
    type: string
    sql: case
         when ${receivable_status} = 'pending' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 <= 0 then '1) current'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 between 0 and 4 then '2) overdue 0 - 4 days'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 between 4 and 10 then '3) overdue 5 - 10 days'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 between 10 and 15 then '4) overdue 11 - 15 days'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 between 15 and 20 then '5) overdue 16 - 20 days'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 between 20 and 30 then '6) overdue 21 - 30 days'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 between 30 and 60 then '7) overdue 31 - 60 days'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 between 60 and 90 then '8) overdue 61 - 90 days'
         when ${receivable_status} = 'overdue' and datediff(hour, ${due_date_date}, current_timestamp()) / 24 > 90 then '9) overdue 90+ days'
      end  ;;
    description: "Overdue invoices in Pending Status only"
  }

  dimension: days_overdue {
    type: number
    sql:  case when ${receivable_status} = 'overdue'
      then datediff(hour, ${due_date_date}, CURRENT_DATE())/24 end;;
    description: "Days since due for all Invoices Statuses"
  }

  dimension: early_payout_fee {
    type: number
    group_label: "Early Payout"
    sql: abs(${TABLE}."EARLY_PAYOUT_FEE") ;;
    description: " Early Payout Fee"
  }

  dimension: early_payout_fee_USD {
    type: number
    group_label: "Early Payout"
    sql: abs(round(${TABLE}."EARLY_PAYOUT_FEE_USD",2)) ;;
    description: " Early Payout Fee in USD"
  }

  dimension_group: first_client_compliance_review_approved {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_CLIENT_COMPLIANCE_REVIEW_APPROVED_AT" ;;
  }

  ###################
  # NetX dimensions #
  ###################

  dimension: organization_payment_terms_id {
    description: "Id of organization payment terms"
    type: number
    sql: ${TABLE}."ORGANIZATION_PAYMENT_TERMS_ID" ;;
  }

  dimension: netx_description {
    type: string
    sql: ${TABLE}."NETX_DESCRIPTION";;
    description: "Description of the payment terms, example Net 30, Net 15."
  }

  dimension: netx_type {
    type: string
    sql: ${TABLE}."NETX_TYPE" ;;
    description: "To indicate the type of payment terms set,"
  }

  dimension: netx_days_until_payment_due {
    type: number
    sql: ${TABLE}."NETX_DAYS_UNTIL_PAYMENT_DUE" ;;
    description: "To indicate total days until a client payment becomes due, example having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel."
  }

  dimension_group: netx_due_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      week_of_year,
      month,
      quarter,
      year
    ]
    group_label: "Due dates"
    sql: CAST(${TABLE}."NETX_DUE_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Due date accounting for the NetX terms."
  }

  dimension: is_net_payment_terms {
    type: yesno
    sql: ${organization_payment_terms_id} is not null ;;
    description: "True if it has Net payment terms (has organization payment terms ID on the invoice)."
  }

  dimension: is_netx_paid_late {
    type:  yesno
    sql: case when ${money_received_time} is not null then (${netx_due_date_time} < ${money_received_time}) end ;;
    description: "True if it was paid even accounting for Net payment terms. Only use with Net payment terms invoices."
  }

  ##################################
  # Deel internal fee aggregations
  ##################################


  dimension: total_saas_fee_local_currency {
    description: "Total SaaS fee in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_SAAS_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_custom_domain_fee_local_currency {
    description: "Total custom domain fee in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CUSTOM_DOMAIN_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_equipment_fee_local_currency {
    description: "Total equipment fee in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_EQUIPMENT_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_dpa_fee_local_currency {
    description: "Total DPA fee in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DPA_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_outstanding_balance_local_currency {
    description: "Total outstanding balance in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_OUTSTANDING_BALANCE_LOCAL_CURRENCY" ;;
  }

  dimension: total_deel_premium_fee_local_currency {
    description: "Total Deel premium fee in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_PREMIUM_FEE_LOCAL_CURRENCY" ;;
  }

  dimension: total_deel_fees_local_currency {
    description: "Total Deel fees in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_FEES_LOCAL_CURRENCY" ;;
  }

  dimension: total_contractor_services_local_currency {
    description: "Total contractor services in local currency for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CONTRACTOR_SERVICES_LOCAL_CURRENCY" ;;
  }

  dimension: total_saas_fee_usd {
    description: "Total SaaS fee in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_SAAS_FEE_USD" ;;
  }

  dimension: total_custom_domain_fee_usd {
    description: "Total SaaS fee in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CUSTOM_DOMAIN_FEE_USD" ;;
  }

  dimension: total_equipment_fee_usd {
    description: "Total equipment fee in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_EQUIPMENT_FEE_USD" ;;
  }

  dimension: total_dpa_fee_usd {
    description: "Total DPA fee in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DPA_FEE_USD" ;;
  }

  dimension: total_outstanding_balance_usd {
    description: "Total outstanding balance in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_OUTSTANDING_BALANCE_USD" ;;
  }

  dimension: total_deel_premium_fee_usd {
    description: "Total Deel premium fee in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_PREMIUM_FEE_USD" ;;
  }

  dimension: total_deel_fees_usd {
    description: "Total Deel fees in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_FEES_USD" ;;
  }

  dimension: total_contractor_services_usd {
    description: "Total contractor services in USD for parent invoice, aggregated over child invoices"
    type: number
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_CONTRACTOR_SERVICES_USD" ;;
  }

  dimension: is_pro_rata {
    description: "If a pro rata type invoice line item is present"
    type: yesno
    sql: iff(${TABLE}."PRO_RATA" is not null, true, false);;
  }

  dimension: pro_rata_percentage {
    description: "Invoice amount divided by the sum of invoice amount plus abs(pro_rata)"
    type: number
    label: "Pro-Rata %"
    value_format: "0.00%"
    sql: ${TABLE}."PRO_RATA_PERCENTAGE" ;;
  }

  dimension: is_first_time_parent_invoice_per_client {
    description: "Whether or not the (parent) invoice is the first parent invoice for a given client"
    type: yesno
    group_label: "Flag - is the first time parent invoice per client (there is no other invoice paid)."
    sql: ${TABLE}."IS_FIRST_TIME_PARENT_INVOICE_PER_CLIENT" ;;
  }

  dimension: was_ever_first_time_parent_invoice_per_client {
    description: "Whether or not the (parent) invoice was ever the first time parent invoice for a given client"
    type: yesno
    group_label: "Flag - is the first time parent invoice per client (there is no other invoice paid)."
    sql: ${TABLE}."WAS_EVER_FIRST_TIME_PARENT_INVOICE_PER_CLIENT" ;;
  }

  dimension: refund_for {
    description: "this invoice refunds the invoice with the mentioned id"
    type: number
    sql: ${TABLE}."REFUND_FOR" ;;
  }

  dimension: is_full_refund {
    description: "Whether or not the (credit note) invoice amount is equal to the amount on the invoice being refunded"
    type: yesno
    sql: ${TABLE}."IS_FULL_REFUND" ;;
  }

  dimension: is_full_credit_note {
    description: "If the invoice is a credit note and is_full_refund = Yes"
    type: yesno
    sql:
        case
            when ${type} = 'CREDIT_NOTE' and ${is_full_refund} = 'Yes' then true end ;;
  }

  #####################
  # CUSTOM DIMENSIONS #
  #####################

  dimension: does_credit_note_amount_match_severance_accrual {
    description: "Whether or not the amount on the credit note matches the sum of severance accrual line items. This indicates that the credit note invoice is only for severance accrual."
    type: yesno
    sql: ${TABLE}."DOES_CREDIT_NOTE_AMOUNT_MATCH_SEVERANCE_ACCRUAL";;
  }

  dimension: does_credit_note_amount_match_mgmt_fee {
    description: "Whether or not the amount on the credit note matches the sum of management fee line items. This indicates that the credit note invoice is only for management fees."
    type: yesno
    sql: ${TABLE}."DOES_CREDIT_NOTE_AMOUNT_MATCH_MGMT_FEE";;
  }

  dimension: was_remediated_before_payment {
    type: yesno
    description: "Flag for invoices that were remediated before payment"
    sql:
         case
          when
            ${type} = 'PAYMENT'
            and ${status} = 'credited'
            and ${skipped_reason} is not null
            and ${is_parent_invoice} = FALSE
            and ${admin_invoice_cycle_type} = 'cycle'
          then true else false end ;;
  }

  dimension: was_remediated_after_payment {
    type: yesno
    description: "Flag for credit notes that were part of remediation after payment"
    sql:
         case
          when ${type} = 'CREDIT_NOTE'
            and ${refunded_invoice_type} = 'PAYMENT'
            and ${is_parent_invoice} = FALSE
            and ${admin_invoice_cycle_type} = 'cycle'
            and ${credit_reason} is not null
            and ${does_credit_note_amount_match_severance_accrual} = false
            and ${does_credit_note_amount_match_mgmt_fee} = false
          then true else false end ;;
  }

  dimension: was_remediated_before_or_after_payment {
    type: yesno
    description: "Flag for invoices/credit notes that were remediated before OR after payment"
    sql:
         case
          when ${was_remediated_before_payment} = TRUE
            or ${was_remediated_after_payment} = TRUE
          then true else false
        end ;;
  }

  dimension: time_from_issued {
    description: "Days from when the invoice was issued to now"
    type: number
    label: "In days"
    group_label: "Time from issued"
    sql: datediff(day, ${issued_date}, CURRENT_DATE()) ;;
  }

  dimension: time_from_created {
    description: "Days from when the invoice was created to now"
    type: number
    label: "In days"
    group_label: "Time from created"
    sql: datediff(day, ${created_date}, CURRENT_DATE()) ;;
  }

  dimension: time_from_paid {
    description: "Days from when the invoice was created to now"
    type: number
    label: "In days"
    group_label: "Time from paid"
    sql: datediff(day, ${created_date}, CURRENT_DATE()) ;;
  }

  dimension: time_to_process {
    description: "Hours from when the invoice was paid to to processed"
    type: number
    label: "In hours"
    group_label: "Time to process"
    sql: datediff(minute, ${paid_time}, ${payment_processed_time}) / 60 ;;
  }

  dimension: first_time_invoice_review {
    type: number
    label: "In Hours"
    group_label: "Time to First Invoice Review"
    sql: case
          when datediff(minute, ${created_time}, ${first_client_compliance_review_approved_time}) >=0
          then datediff(minute, ${created_time}, ${first_client_compliance_review_approved_time}) / 60
          else 0
          end;;
    description: "Time between first client invoice created and client Compliance Review Approved"
  }

  dimension: payment_method_is_manual_or_direct_debit {
    type: string
    sql:  case when ${payment_method} in ('stripe_card','transferwise','bank_transfer','mercury_wire') then 'manual'
          else 'direct_debit'
    end   ;;
    description: "Indicates if payment was manual or direct debit"
  }

  dimension: is_direct_debit {
    description: "If the invoice payment method is: stripe_card, transferwise, brank_transfer, or mercury_wire"
    type: yesno
    sql: ${payment_method} not in ('stripe_card','transferwise','bank_transfer','mercury_wire');;
  }

  dimension: days_paid_before_due {
    description: "Days between the invoice being paid and first_due"
    type: number
    sql: datediff(day, ${paid_time}, ${first_due_time}) ;;
  }

  dimension: days_money_received_after_issue {
    description: "Days between when the invoice was issued and money_received"
    type: number
    value_format: "0.00"
    sql: datediff(hour, ${issued_time},  ${money_received_time}) / 24;;
  }

  dimension: hour_money_received_after_issue {
    description: "Hours between invoice being issued and money_received"
    type: number
    value_format: "0.00"
    sql: datediff(minute, ${issued_time},  ${money_received_time}) / 60;;
  }

  dimension: hour_group_money_received_after_issue {
    description: "Grouping category for hour_money_received_after_issue"
    type: string
    sql: case
          when ${hour_money_received_after_issue} < 0 then '1. <0h'
          when ${hour_money_received_after_issue} < 1 then '2. <1h'
          when ${hour_money_received_after_issue} < 10 then '3. 1h-10h'
          when ${hour_money_received_after_issue} < 50 then '4. 10h-50h'
          when ${hour_money_received_after_issue} < 100 then '5. 50h-100h'
          else '6. 100h+'
        end
    ;;
  }

  dimension: is_updated_after_25th {
    description: "If the invoice is updated after the 25th day of the month"
    type: yesno
    sql: date_part(day,${updated_raw}) >= 25 ;;
  }

  dimension: days_paid_after_issue_and_review_cutoff {
    description: "Grouping category for days paid after issue and review cutoff"
    type:  string
    sql: case
          when datediff(day, ${issued_time}, ${paid_time}) < 0 then '1) before issue date'
          when datediff(day, ${issued_time}, ${paid_time}) < ${team.invoicereviewdays} then '2) early (during review period)'
          when datediff(day, ${issued_time}, ${paid_time}) = ${team.invoicereviewdays} then '3) on-time'
          else '4) late (review period ended)'
        end ;;
  }

  dimension: days_paid_before_due_cutoff {
    description: "Grouping category for days paid before due cutoff"
    type: string
    sql: case
          when datediff(day, ${paid_time}, ${first_due_time}) > 0 then '1) before due date'
          when datediff(day, ${paid_time}, ${first_due_time}) = 0 then '2) on due date'
          else '3) after due date'
        end ;;
  }

  dimension: hs_from_issued_to_paid {
    description: "Hours from when invoice was issued to paid"
    type: number
    value_format: "0.00"
    sql: datediff(hour, ${issued_time},  ${paid_time});;
  }

  dimension: hs_from_issued_to_paid_inside_sla {
    type: yesno
    sql: case when ${hs_from_issued_to_paid} <= 24 then true else false end;;
    description: "To Flag if time from issued to paid took place within SLA (24h)."
  }

  dimension: hs_from_paid_to_processed {
    description: "Hours from when invoice was paid to processed"
    type: number
    value_format: "0.00"
    sql: datediff(hour, ${paid_time},  ${processed_time});;
  }

  dimension: hs_from_paid_to_processed_inside_sla {
    type: yesno
    sql: case when ${hs_from_paid_to_processed} <= 24 then true else false end;;
    description: "To Flag if time from paid to processed took place within SLA (24h)."
  }

  dimension: fee_usd {
    description: "Fee in USD"
    type: number
    value_format: "0.00"
    sql: ifnull(${fee}/${fx_rate},0) ;;
  }


  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
    END ;;
  }

  dimension: is_processed_late {
    type: yesno
    sql: case when ${is_parent_invoice}=false then DATEDIFF('DAY', ${due_date_time}, ${processed_time}) > 0 end;;
    description: "Only relevant for child invoices."
  }

  dimension: is_processed_on_time {
    type: yesno
    sql: case when ${is_parent_invoice}=false then DATEDIFF('DAY', ${due_date_time}, ${processed_time}) <= 0 end;;
    description: "Only relevant for child invoices."
    hidden: yes
  }

  dimension: days_to_process_against_due_date {
    type: number
    sql: datediff(day, ${due_date_time}, ${processed_time}) ;;
    description: "The difference between processed_at and due_date in days (i.e., negative integer means invoice was processed before due date)."
  }


  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      invoice_id,
      issued_date,
      first_due_time,
      paid_date,
      type,
      status,
      receivable_status,
      amount_usd]
  }

  set: invoice_error_remediation_detail {
    fields: [
      invoice_id,
      organization_id,
      admin_dash_link,
      fact_contracts.admin_dash_link,
      refunded_invoice_admin_dash_link,
      does_credit_note_amount_match_severance_accrual,
      does_credit_note_amount_match_mgmt_fee,
      was_remediated_before_payment,
      was_remediated_after_payment,
      amount,
      amount_usd,
      issued_date,
      paid_date,
      type,
      status,
      credit_reason,
      skipped_reason]
  }

  ################
  ### MEASURES ###
  ################

  measure: count {
    description: "Count of invoices"
    type: count
    drill_fields: [detail*]
  }

  measure: active_contracts {
    description: "Distinct count of contract_id"
    type: count_distinct
    sql:  ${contract_id} ;;
  }

  measure: count_po_number {
    label: "Count invoices with PO number"
    description: "Count of invoices with a PO number attached to them"
    type: count
    filters: [po_number: "-NULL"]
  }


  measure: count_cancelled {
    description: "Count of invoices with status = cancelled"
    type: sum
    sql: case
            when ${status} = 'cancelled' then 1
            else 0
          end;;
    drill_fields: [detail*]
  }

  measure: count_failed {
    description: "Count of invoices with status = failed"
    type: sum
    sql: case
            when ${status} = 'failed' then 1
            else 0
          end;;
    drill_fields: [detail*]
  }

  # AutomationRules.type = 'INVOICE_AI'
  measure: count_automated_ai {
    description: "Count of invoices with automation_rule_id = 5 or 9"
    type: sum
    sql: case
          when ${automation_rule_id} in (5, 9) then 1
          else 0
        end;;
    drill_fields: [detail*]
  }

  measure: count_automated {
    description: "Count of invoices where automation_rule_id > 0 or automation_rule_id = -202"
    type: sum
    sql: case
          when ${automation_rule_id} > 0 or ${automation_rule_id} = -202 then 1
          else 0
        end;;
    drill_fields: [detail*]
  }

  measure: count_autopay {
    description: "Count of invoices where autopay_rule_id = 6 or 7"
    type: sum
    sql: case
          when ${autopay_rule_id} in (6, 7) then 1
          else 0
        end;;
    drill_fields: [detail*]
  }

  measure: count_exact_paid {
    description: "Count of invoices where actual_amount_paid is null"
    type: sum
    sql: case
          when ${actual_amount_paid} is null then 1
          else 0
        end;;
    drill_fields: [detail*]
  }

  measure: count_not_late_paid {
    description: "Count of invoices where days_paid_before_due >= 0"
    type: sum
    sql: case
          when ${days_paid_before_due} >= 0 then 1
          else 0
        end;;
    drill_fields: [detail*]
  }

  measure: count_processed_late {
    description: "Distinct count of invoices where is_processed_late = Yes"
    type: count_distinct
    filters: [is_processed_late: "yes"]
    sql: ${invoice_id};;
    group_label: "Child Invoice On time measures"
    drill_fields: [detail*]
  }

  measure: count_processed_on_time {
    description: "Distinct count of invoices where is_processed_on_time = Yes"
    type: count_distinct
    filters: [is_processed_on_time: "yes"]
    sql: ${invoice_id};;
    group_label: "Child Invoice On time measures"
    drill_fields: [detail*]
  }

  measure: count_eor_invoices {
    description: "Count of invoices where is_eor_invoice = Yes"
    type: sum
    sql: case
          when ${is_eor_invoice} then 1
          else 0
        end;;
    drill_fields: [detail*]
  }

  measure: count_organizations {
    description: "Distinct count of organization_id"
    type: count_distinct
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_late_payer_organization {
    description: "Distinct count of organization_id when days_paid_before_due < 0"
    type: count_distinct
    sql: case
          when ${days_paid_before_due} < 0 then ${organization_id}
        end;;
    drill_fields: [detail*]
  }

  measure: count_clients {
    description: "Distinct count of client_profile_id"
    type: count_distinct
    sql: ${client_profile_id};;
    drill_fields: [detail*]
  }

  measure: count_late_payer_clients {
    description: "Distinct count of clint_profile_id when days_paid_before_due < 0"
    type: count_distinct
    sql: case
          when ${days_paid_before_due} < 0 then ${client_profile_id}
        end;;
    drill_fields: [detail*]
  }

  measure: count_transactions {
    description: "Distinct count of transaction_id"
    type: count_distinct
    sql:  ${transaction_id};;
    drill_fields: [detail*]
  }

  measure: count_late_paid_transactions {
    description: "Distinct count of transaction_id when days_paid_before_due < 0"
    type: count_distinct
    sql: case
          when ${days_paid_before_due} < 0 then ${transaction_id}
        end;;
    drill_fields: [detail*]
  }

  measure: count_adjusted_invoices {
    description: "Distinct count of invoices when is_adjusted = Yes"
    type: count_distinct
    filters: [is_adjusted: "Yes"]
    sql:case when ${is_adjusted} = 'Yes' then ${invoice_id} end;;
    drill_fields: [detail*]
  }

  measure: count_full_credit_notes {
    description: "Distinct count of invoices when is_full_credit_note = Yes"
    type: count_distinct
    filters: [is_full_credit_note: "Yes"]
    sql:case when ${is_full_credit_note} = 'Yes' then ${invoice_id} end;;
    drill_fields: [detail*]
  }

  measure: count_remediated_before_payment {
    description: "Distinct count of invoices when was_remediated_before_payment = Yes"
    type: count_distinct
    filters: [was_remediated_before_payment: "Yes"]
    sql:${invoice_id} ;;
    drill_fields: [invoice_error_remediation_detail*]
  }

  measure: count_remediated_after_payment {
    description: "Distinct count of refund_for invoice ids when was_remediated_after_payment = Yes"
    type: count_distinct
    filters: [was_remediated_after_payment: "Yes"]
    sql:${refund_for} ;;
    drill_fields: [invoice_error_remediation_detail*]
  }

  measure: sum_mediated_payment {
    type: number
    description: "This field is calculated as the sum of Remediated before payment + Remediated after payment fields."
    sql:${count_remediated_before_payment} + ${count_remediated_after_payment};;
    drill_fields: [invoice_error_remediation_detail*]
  }

  measure: count_on_time_netx_invoices {
    description: "Distinct count of invoices when money_received_time < due_date_time"
    type: count_distinct
    sql: case when ${money_received_time} < ${due_date_time} then ${invoice_id} end ;;
    filters: [is_net_payment_terms: "true", status: "paid"]
  }

  measure: count_saas_fee_invoice_contracts {
    description: "Distinct count of saas_fees_contract_id"
    type: count_distinct
    sql: ${saas_fees_contract_id} ;;
    filters: [saas_fees_contract_id: "-NULL"]
  }

  measure: sum_amount {
    description: "Sum of invoice amount"
    type: sum
    sql:  ${amount} ;;
    drill_fields: [detail*]
  }

  measure: sum_amount_usd {
    description: "Sum of invoice amount in USD"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:  ${amount_usd} ;;
    drill_fields: [detail*]
  }

  measure: sum_amount_usd_mtd {
    description: "Sum of invoice amount in USD mtd by paid timestamp"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when date_part('day', ${paid_raw}) <= date_part('day', current_date()) then ${amount_usd} end;;
    drill_fields: [detail*]
  }

  measure: sum_amount_usd_mtd_by_issue_date {
    description: "Sum of invoice amount in USD mtd by issued timestamp"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when date_part('day', ${issued_raw}) <= date_part('day', current_date()) then ${amount_usd} end;;
    drill_fields: [detail*]
  }

  measure: sum_amount_usd_on_time_netx_invoices {
    description: "Sum of invoice amount in USD when money_received_Time < due_date_time"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${money_received_time} < ${due_date_time} then ${amount_usd} end ;;
    filters: [is_net_payment_terms: "true", status: "paid"]
  }

  measure: average_days_past_due_date {
    type: average
    value_format: "0.00"
    sql:  datediff('day', ${due_date_time}, ${money_received_time}) ;;
    filters: [is_net_payment_terms: "true", status: "paid"]
    description: "Average number of days past due date for NetX invoices. It can be negative as well."
  }

  measure: average_amount_usd{
    description: "Average of amount in USD"
    type: average
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:  ${amount_usd} ;;
  }

  measure: average_time_to_process{
    description: "Average of time_to_process"
    type: average
    value_format: "0.00"
    sql: ${time_to_process};;
  }

  measure: average_time_to_first_invoice_review{
    description: "Average of first_time_invoice_review"
    type: average
    value_format: "0.00"
    sql: ${first_time_invoice_review};;
  }

  measure: hours_to_process_p10 {
    description: "10th percentile of time_to_process"
    group_label: "Time to process [hours]"
    label: "p10"
    type: percentile
    percentile: 10
    value_format: "0.00"
    sql: ${time_to_process};;
  }

  measure: hours_to_process_p50 {
    description: "50th percentile (median) of time_to_process"
    group_label: "Time to process [hours]"
    label: "p50 (median)"
    type: median
    value_format: "0.00"
    sql: ${time_to_process};;
  }

  measure: hours_to_process_p90 {
    description: "90th percentile of time_to_process"
    group_label: "Time to process [hours]"
    label: "p90"
    type: percentile
    percentile: 90
    value_format: "0.00"
    sql: ${time_to_process};;
  }

  measure: sum_early_payout_fee {
    description: "Sum of early_payout_fee"
    type: sum
    group_label: "Early Payout - measures"
    sql: ${early_payout_fee} ;;
    drill_fields: [invoice_id, early_payout_fee, early_payout_fee_USD, amount, amount_usd ]
  }

  measure: sum_early_payout_fee_USD {
    description: "Sum of early_payout_fee in USD"
    type: sum
    group_label: "Early Payout - measures"
    sql: ${early_payout_fee_USD} ;;
    drill_fields: [invoice_id, early_payout_fee, early_payout_fee_USD, amount, amount_usd ]
  }

  measure: sum_fee {
    description: "Sum of invoice fee"
    type: sum
    sql: ${fee} ;;
    value_format: "0.00"
    drill_fields: [invoice_id, fee, amount, amount_usd ]
  }

  measure: sum_fee_usd {
    description: "Sum of invoice fee in USD"
    type: sum
    sql: ${fee_usd} ;;
    value_format: "0.00"
    drill_fields: [invoice_id, fee, fee_usd, amount, amount_usd ]
  }

  measure: sum_payment_amount {
    description: "Sum of invoice payment amount"
    type: sum
    sql:  ${payment_amount} ;;
    drill_fields: [detail*]
  }

  measure: sum_payment_amount_usd {
    description: "Sum of invoice payment amount in USD"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:  ${payment_amount_usd} ;;
    drill_fields: [detail*]
  }

  measure: sum_payment_amount_usd_mtd {
    description: "Sum of invoice payment amount mtd"
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when date_part('day', ${paid_raw}) <= date_part('day', current_date()) then ${payment_amount_usd} end;;
    drill_fields: [detail*]
  }

  measure: average_payment_amount_usd{
    description: "Average invocie payment amount in USD"
    type: average
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql:  ${payment_amount_usd} ;;
  }

###############################################
# Invoice Component Breakdown by Typ Measures #
###############################################


  measure: sum_total_saas_fee_local_currency {
    description: "Sum of total_saas_fee_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_saas_fee_local_currency} ;;
  }

  measure: sum_total_custom_domain_fee_local_currency {
    description: "Sum of total_custom_domain_fee_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_custom_domain_fee_local_currency} ;;
  }

  measure: sum_total_equipment_fee_local_currency {
    description: "Sum of total_equipment_fee_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_equipment_fee_local_currency} ;;
  }

  measure: sum_total_dpa_fee_local_currency {
    description: "Sum of total_dpa_fee_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_dpa_fee_local_currency} ;;
  }

  measure: sum_total_outstanding_balance_local_currency {
    description: "Sum of total_outstanding_balance_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_outstanding_balance_local_currency} ;;
  }

  measure: sum_total_deel_premium_fee_local_currency {
    description: "Sum of total_deel_premium_fee_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_deel_premium_fee_local_currency} ;;
  }

  measure: sum_total_deel_fees_local_currency {
    description: "Sum of total_deel_fees_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_FEES_LOCAL_CURRENCY" ;;
  }

  measure: sum_total_contractor_services_local_currency {
    description: "Sum of total_contractor_services_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_contractor_services_local_currency} ;;
  }

  measure: sum_total_saas_fee_usd {
    description: "Sum of total_saas_fee_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_saas_fee_usd} ;;
  }

  measure: sum_total_custom_domain_fee_usd {
    description: "Sum of total_custom_domain_fee_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_custom_domain_fee_usd};;
  }

  measure: sum_total_equipment_fee_usd {
    description: "Sum of total_equipment_fee_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_equipment_fee_usd} ;;
  }

  measure: sum_total_dpa_fee_usd {
    description: "Sum of total_dpa_fee_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_dpa_fee_usd} ;;
  }

  measure: sum_total_outstanding_balance_usd {
    description: "Sum of total_outstanding_balance_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_outstanding_balance_usd} ;;
  }

  measure: sum_total_deel_premium_fee_usd {
    description: "Sum of total_deel_premium_fee_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_deel_premium_fee_usd} ;;
  }

  measure: sum_total_deel_fees_usd {
    description: "Sum of total_deel_fees_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_deel_fees_usd} ;;
  }

  measure: sum_total_contractor_services_usd {
    description: "Sum of total_contractor_services_usd"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${total_contractor_services_usd} ;;
  }

  measure: count_hs_from_issued_to_paid_inside_sla {
    label: "Count Invoices paid inside SLA (24h)"
    type: count_distinct
    filters: {
      field: hs_from_issued_to_paid_inside_sla
      value: "Yes"
    }
    sql: ${invoice_id};;
    drill_fields: [detail*]
    description: "Count Invoices that were paid inside SLA (24h from issued to paid)."
  }

  measure: pct_autopay_inside_sla {
    label: "% paid inside SLA (24h)"
    type: number
    sql: 1.00 * ${count_hs_from_issued_to_paid_inside_sla}/nullif(${count},0) ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "% Invoices that were paid inside SLA (24h from issued to paid)."
  }

  measure: count_hs_from_paid_to_processed_inside_sla {
    label: "Count Invoices processed inside SLA (24h)"
    type: count_distinct
    filters: {
      field: hs_from_paid_to_processed_inside_sla
      value: "Yes"
    }
    sql: ${invoice_id};;
    drill_fields: [detail*]
    description: "Count Invoices that were paid inside SLA (24h from issued to paid)."
  }

  measure: pct_processed_inside_sla {
    label: "% processed inside SLA (24h)"
    type: number
    sql: 1.00 * ${count_hs_from_paid_to_processed_inside_sla}/nullif(${count},0) ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "% Invoices that were processed inside SLA (24h from paid to processed)."
  }

  measure: pct_processed_late {
    type: number
    sql: 1.00 * ${count_processed_late}/nullif(${count},0) ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    group_label: "Child Invoice On time measures"
    description: "% Child Invoices that were processed after their due date."
  }

  measure: pct_processed_on_time {
    type: number
    sql: 1.00 * ${count_processed_on_time}/nullif(${count},0) ;;
    drill_fields: [detail*]
    value_format_name: percent_1
    group_label: "Child Invoice On time measures"
    description: "% Child Invoices that were processed before their due date."
  }

####################################
# Hourly Report Pivoted Measures #
####################################

  # SUM

  measure: sum_accrued_holiday {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${accrued_holiday} ;;
    drill_fields: [invoice_id, type, accrued_holiday]
  }

  measure: sum_accrued_holiday_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${accrued_holiday_usd} ;;
    drill_fields: [invoice_id, type, accrued_holiday, accrued_holiday_usd]
  }

  measure: sum_additional_fee {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${additional_fee} ;;
    drill_fields: [invoice_id, type, additional_fee]
  }

  measure: sum_additional_fee_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${additional_fee} ;;
    drill_fields: [invoice_id, type, additional_fee, additional_fee_usd]
  }

  measure: sum_allowance {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${allowance} ;;
    drill_fields: [invoice_id, type, allowance]
  }

  measure: sum_allowance_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${allowance_usd} ;;
    drill_fields: [invoice_id, type, allowance, allowance_usd]
  }

  measure: sum_bonus {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${bonus} ;;
    drill_fields: [invoice_id, type, bonus]
  }

  measure: sum_bonus_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${bonus_usd} ;;
    drill_fields: [invoice_id, type, bonus, bonus_usd]
  }

  measure: sum_commission {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${commission} ;;
    drill_fields: [invoice_id, type, commission]
  }

  measure: sum_commission_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${commission_usd} ;;
    drill_fields: [invoice_id, type, commission,commission_usd]
  }

  measure: sum_deduction {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deduction} ;;
    drill_fields: [invoice_id, type, deduction]
  }

  measure: sum_deduction_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deduction_usd} ;;
    drill_fields: [invoice_id, type, deduction, deduction_usd]
  }

  measure: sum_deposit {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deposit} ;;
    drill_fields: [invoice_id, type, deposit]
  }

  measure: sum_deposit_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deposit_usd} ;;
    drill_fields: [invoice_id, type, deposit, deposit_usd]
  }

  measure: sum_employer_cost {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${employer_cost} ;;
    drill_fields: [invoice_id, type, employer_cost]
  }

  measure: sum_employer_cost_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${employer_cost_usd} ;;
    drill_fields: [invoice_id, type, employer_cost, employer_cost_usd]
  }

  measure: sum_expense {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${expense} ;;
    drill_fields: [invoice_id, type, expense]
  }

  measure: sum_expense_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${expense_usd} ;;
    drill_fields: [invoice_id, type, expense, expense_usd]
  }

  measure: sum_health_allowance {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_allowance} ;;
    drill_fields: [invoice_id, type, health_allowance]
  }

  measure: sum_health_allowance_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_allowance_usd} ;;
    drill_fields: [invoice_id, type, health_allowance, health_allowance_usd]
  }

  measure: sum_health_benefit {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_benefit} ;;
    drill_fields: [invoice_id, type, health_benefit]
  }

  measure: sum_health_benefit_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_benefit_usd} ;;
    drill_fields: [invoice_id, type, health_benefit, health_benefit_usd]
  }

  measure: sum_health_insurance_fee {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_insurance_fee} ;;
    drill_fields: [invoice_id, type, health_insurance_fee]
  }

  measure: sum_health_insurance_fee_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_insurance_fee_usd} ;;
    drill_fields: [invoice_id, type, health_insurance_fee, health_insurance_fee_usd]
  }

  measure: sum_management_fee {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${management_fee} ;;
    drill_fields: [invoice_id, type, management_fee]
  }

  measure: sum_management_fee_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${management_fee_usd} ;;
    drill_fields: [invoice_id, type, management_fee_usd]
  }

  measure: sum_offcycle {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${offcycle} ;;
    drill_fields: [invoice_id, type, offcycle]
  }

  measure: sum_offcycle_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${offcycle_usd} ;;
    drill_fields: [invoice_id, type, offcycle, offcycle_usd]
  }

  measure: sum_other {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${other} ;;
    drill_fields: [invoice_id, type, other]
  }

  measure: sum_other_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${other_usd} ;;
    drill_fields: [invoice_id, type, other, other_usd]
  }

  measure: sum_overtime {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${overtime} ;;
    drill_fields: [invoice_id, type, overtime]
  }

  measure: sum_overtime_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${overtime_usd} ;;
    drill_fields: [invoice_id, type, overtime, overtime_usd]
  }

  measure: sum_pension {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pension} ;;
    drill_fields: [invoice_id, type, pension]
  }

  measure: sum_pension_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pension_usd} ;;
    drill_fields: [invoice_id, type, pension, pension_usd]
  }

  measure: sum_pro_rata {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pro_rata} ;;
    drill_fields: [invoice_id, type, pro_rata]
  }

  measure: sum_pro_rata_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pro_rata_usd} ;;
    drill_fields: [invoice_id, type, pro_rata, pro_rata_usd]
  }

  measure: sum_refund {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${refund} ;;
    drill_fields: [invoice_id, type, refund]
  }

  measure: sum_refund_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${refund_usd} ;;
    drill_fields: [invoice_id, type, refund, refund_usd]
  }

  measure: sum_severance {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${severance} ;;
    drill_fields: [invoice_id, type, severance]
  }

  measure: sum_severance_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${severance} ;;
    drill_fields: [invoice_id, type, severance, severance_usd]
  }

  measure: sum_signing_bonus {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus} ;;
    drill_fields: [invoice_id, type, signing_bonus]
  }

  measure: sum_signing_bonus_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus_usd} ;;
    drill_fields: [invoice_id, type, signing_bonus, signing_bonus_usd]
  }

  measure: sum_signing_bonus_employer_cost {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus_employer_cost} ;;
    drill_fields: [invoice_id, type, signing_bonus_employer_cost]
  }

  measure: sum_signing_bonus_employer_cost_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus_employer_cost_usd} ;;
    drill_fields: [invoice_id, type, signing_bonus_employer_cost, signing_bonus_employer_cost_usd]
  }

  measure: sum_task {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${task} ;;
    drill_fields: [invoice_id, type, task]
  }

  measure: sum_task_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${task_usd} ;;
    drill_fields: [invoice_id, type, task, task_usd]
  }

  measure: sum_vat {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${vat} ;;
    drill_fields: [invoice_id, type, vat]
  }

  measure: sum_vat_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${vat_usd} ;;
    drill_fields: [invoice_id, type, vat, vat_usd]
  }

  measure: sum_witholding_tax {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${witholding_tax} ;;
    drill_fields: [invoice_id, type, witholding_tax]
  }

  measure: sum_witholding_tax_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${witholding_tax_usd} ;;
    drill_fields: [invoice_id, type, witholding_tax, witholding_tax_usd]
  }

  measure: sum_work_salary {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${work_salary} ;;
    drill_fields: [invoice_id, type, work_salary]
  }

  measure: sum_work_salary_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${work_salary_usd} ;;
    drill_fields: [invoice_id, type, work_salary, work_salary_usd]
  }

  measure: sum_shield_service {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${shield_service} ;;
    drill_fields: [invoice_id, type, shield_service]
  }

  measure: sum_shield_service_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${shield_service_usd} ;;
    drill_fields: [invoice_id, type, shield_service, shield_service_usd]
  }

  measure: sum_milestone {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${milestone} ;;
    drill_fields: [invoice_id, type, milestone]
  }

  measure: sum_milestone_usd {
    type: sum
    group_label: "Hourly Report Breakdown - measures"
    sql: ${milestone_usd} ;;
    drill_fields: [invoice_id, type, milestone, milestone_usd]
  }


  # AVERAGE

  measure: avg_accrued_holiday {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${accrued_holiday} ;;
    drill_fields: [invoice_id, type, accrued_holiday]
  }

  measure: avg_additional_fee {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${additional_fee} ;;
    drill_fields: [invoice_id, type, additional_fee]
  }

  measure: avg_allowance {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${allowance} ;;
    drill_fields: [invoice_id, type, allowance]
  }

  measure: avg_bonus {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${bonus} ;;
    drill_fields: [invoice_id, type, bonus]
  }

  measure: avg_commission {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${commission} ;;
    drill_fields: [invoice_id, type, commission]
  }

  measure: avg_deduction {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deduction} ;;
    drill_fields: [invoice_id, type, deduction]
  }

  measure: avg_deposit {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${deposit} ;;
    drill_fields: [invoice_id, type, deposit]
  }

  measure: avg_employer_cost {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${employer_cost} ;;
    drill_fields: [invoice_id, type, employer_cost]
  }

  measure: avg_expense {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${expense} ;;
    drill_fields: [invoice_id, type, expense]
  }

  measure: avg_health_allowance {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_allowance} ;;
    drill_fields: [invoice_id, type, health_allowance]
  }

  measure: avg_health_benefit {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_benefit} ;;
    drill_fields: [invoice_id, type, health_benefit]
  }

  measure: avg_health_insurance_fee {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${health_insurance_fee} ;;
    drill_fields: [invoice_id, type, health_insurance_fee]
  }

  measure: avg_management_fee {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${management_fee} ;;
    drill_fields: [invoice_id, type, management_fee]
  }

  measure: avg_management_fee_usd {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${management_fee_usd} ;;
    drill_fields: [invoice_id, type, management_fee_usd]
  }

  measure: avg_offcycle {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${offcycle} ;;
    drill_fields: [invoice_id, type, offcycle]
  }

  measure: avg_other {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${other} ;;
    drill_fields: [invoice_id, type, other]
  }

  measure: avg_overtime {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${overtime} ;;
    drill_fields: [invoice_id, type, overtime]
  }

  measure: avg_pension {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pension} ;;
    drill_fields: [invoice_id, type, pension]
  }

  measure: avg_pro_rata {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${pro_rata} ;;
    drill_fields: [invoice_id, type, pro_rata]
  }

  measure: avg_refund {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${refund} ;;
    drill_fields: [invoice_id, type, refund]
  }

  measure: avg_severance {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${severance} ;;
    drill_fields: [invoice_id, type, severance]
  }

  measure: avg_signing_bonus {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus} ;;
    drill_fields: [invoice_id, type, signing_bonus]
  }

  measure: avg_signing_bonus_employer_cost {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${signing_bonus_employer_cost} ;;
    drill_fields: [invoice_id, type, signing_bonus_employer_cost]
  }

  measure: avg_task {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${task} ;;
    drill_fields: [invoice_id, type, task]
  }

  measure: avg_vat {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${vat} ;;
    drill_fields: [invoice_id, type, vat]
  }

  measure: avg_witholding_tax {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${witholding_tax} ;;
    drill_fields: [invoice_id, type, witholding_tax]
  }

  measure: avg_work_salary {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${work_salary} ;;
    drill_fields: [invoice_id, type, work_salary]
  }

  measure: avg_shield_service {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${shield_service} ;;
    drill_fields: [invoice_id, type, shield_service]
  }

  measure: avg_milestone {
    type: average
    group_label: "Hourly Report Breakdown - measures"
    sql: ${milestone} ;;
    drill_fields: [invoice_id, type, milestone]
  }
}

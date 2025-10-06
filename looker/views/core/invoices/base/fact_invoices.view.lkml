view: fact_invoices {
  sql_table_name:
    -- if dev -- dev_analytics.core.looker_dim_invoices
    -- if prod -- analytics.core.looker_dim_invoices
    ;;


  dimension: domain {
    description: "Invoice Domain - invoice attribution to a product"
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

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
    sql: ${TABLE}."PROFILE_ID" ;;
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

  dimension_group: due {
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
    sql: ${TABLE}."CONVERSION_RATE" ;;
  }

  dimension: fx_rate_payment {
    description: "FX rate used for invoice payment amount"
    type: number
    sql: ${TABLE}."PAYMENT_CONVERSION_RATE" ;;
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

  dimension: pdf_document_label {
    description: "The document label id that is displayed on the invoice PDF, in the format 'INV-XXXX-XXXXXX'"
    type: string
    sql: ${TABLE}."INVOICE_PDF_DOCUMENT_LABEL" ;;
  }

  dimension: is_early_paid {
    description: "if invoice was early paid to contractor"
    type: yesno
    sql: ${TABLE}."IS_EARLY_PAID" ;;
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

  dimension: payment_method_type {
    description: "Type of payment method.
                  * pull: Deel initiates payment, e.g. automatic debit, etc.
                  * push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information"
    type: string
    sql: ${TABLE}."PAYMENT_METHOD_TYPE" ;;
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

  dimension: reconciliation_status {
    description: "Represents the reconciliation status of the payment statement"
    type: string
    sql: ${TABLE}."RECONCILIATION_STATUS" ;;
  }

  dimension: reconciled_amount {
    description: "Real reconciled amount of the payment statement, sum of all the related payment transactions."
    type: number
    sql: ${TABLE}."RECONCILED_AMOUNT" ;;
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

  dimension: is_payable_off_platform {
    description: "Flag to indicate if invoice is paid outside the platform (Yes)"
    type: yesno
    sql: ${TABLE}."IS_PAYABLE_OFF_PLATFORM" ;;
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

  dimension: current_overdue_category {
    type: string
    sql: case
        when ${receivable_status} = 'pending' and datediff(hour, ${due_date}, current_timestamp()) / 24 <= 0 then '1) current'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 between 0 and 4 then '2) overdue 0 - 4 days'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 between 4 and 10 then '3) overdue 5 - 10 days'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 between 10 and 15 then '4) overdue 11 - 15 days'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 between 15 and 20 then '5) overdue 16 - 20 days'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 between 20 and 30 then '6) overdue 21 - 30 days'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 between 30 and 60 then '7) overdue 31 - 60 days'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 between 60 and 90 then '8) overdue 61 - 90 days'
        when ${receivable_status} = 'overdue' and datediff(hour, ${due_date}, current_timestamp()) / 24 > 90 then '9) overdue 90+ days'
      end  ;;
    description: "Overdue invoices in Pending Status only"
  }

  # dimension: days_overdue {
  #   type: number
  #   sql:datediff(day, ${due_date}, ${paid_or_current_date});;
  #   description: "Days since due for all invoices Statuses"
  # }

  dimension: days_since_issued_date {
    type: number
    sql: datediff(day, ${issued_date}, current_date());;
    description: "Difference in days between now and the time the invoice was issued"
  }

  dimension: days_since_issued_date_brackets {
    type: tier
    tiers: [0, 30, 60, 90, 120]
    style: interval
    sql: ${days_since_issued_date} ;;
    description: "Difference in days between now and the time the invoice was issued in brackets"
  }

  dimension: is_currently_overdue {
    group_label: "» Credit Control"
    type: yesno
    sql: iff(${due_date} < current_date() and ${status} in ('pending', 'processing'), true, false);;
    description: "Checks if due date is before overdue limit (current date - 15 days). For Non-NetX works on the child invoice level, for NetX on the parent invoice level"
  }

  dimension: paid_or_current_date {
    group_label: "» Credit Control"
    type: date
    hidden: yes
    sql: coalesce(case when ${payment_method_type} = 'pull' then ${paid_date}
              when ${payment_method_type} = 'push' then ${money_received_date} end, current_date());;
  }

  dimension: days_past_due_date {
    group_label: "» Credit Control"
    type: number
    sql: datediff(day, ${due_date}, ${paid_or_current_date}) ;;
    description: "Day diff between paid date/current date and due date. <0 == invoice was paid on time"
  }

  dimension: days_past_due_buckets {
    group_label: "» Credit Control"
    type: string
    sql: case when ${days_past_due_date} < 0 then '1. Before due date'
            when ${days_past_due_date} = 0 then '2. On due date'
            when ${days_past_due_date} <= 10 then '3. 1-10'
            when ${days_past_due_date} <= 20 then '4. 11-20'
            when ${days_past_due_date} <= 30 then '5. 21-30'
            when ${days_past_due_date} <= 60 then '6. 31-60'
            when ${days_past_due_date} <= 90 then '7. 61-90'
            when ${days_past_due_date} <= 120 then '8. 91-120'
            when ${days_past_due_date} > 120 then '9. 121+' end;;
    description: "Buckets based on day diff between paid date/current date and due date."
  }

  dimension: billing_service_scope {
    group_label: "»Billing Service"
    type: string
    sql: ${TABLE}.billing_service_scope;;
    description: "Name of settings scope."
  }

  dimension: early_payout_fee {
    type: number
    group_label: "Early Payout"
    sql: abs(${TABLE}."EARLY_PAYOUT_FEE") ;;
    description: "Early Payout Fee"
  }

  dimension: fee_credit_applied {
    type: number
    group_label: "»Parent invoice dimensions"
    sql: ${TABLE}."FEE_CREDIT_APPLIED" ;;
    description: "The amount of invoice paid using Deel billing credits"
  }

  dimension: is_paid_with_auto_billing {
    type: yesno
    group_label: "»Parent invoice dimensions"
    sql: ${TABLE}.is_paid_with_auto_billing ;;
    description: "Whether or not the payment statement was paid with auto billing"
  }

  ###################
  # NetX dimensions #
  ###################

  dimension: organization_payment_terms_id {
    description: "Id of organization payment terms"
    type: number
    sql: ${TABLE}."ORGANIZATION_PAYMENT_TERMS_ID" ;;
  }

  dimension: is_net_payment_terms {
    type: yesno
    sql: ${organization_payment_terms_id} is not null ;;
    description: "True if it has Net payment terms (has organization payment terms ID on the invoice)."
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

  dimension: is_netx_paid_late {
    type:  yesno
    sql: case when ${money_received_time} is not null then (${due_date} < ${money_received_time}) end ;;
    description: "True if it was paid even accounting for Net payment terms. Only use with Net payment terms invoices."
  }

  ##################################
  # Deel internal fee aggregations
  ##################################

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

  dimension: refund_for {
    description: "this invoice refunds the invoice with the mentioned id"
    type: number
    sql: ${TABLE}."REFUND_FOR" ;;
  }

  #####################
  # CUSTOM DIMENSIONS #
  #####################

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

  # dimension: days_paid_after_issue_and_review_cutoff {
  #   description: "Grouping category for days paid after issue and review cutoff"
  #   type:  string
  #   sql: case
  #         when datediff(day, ${issued_time}, ${paid_time}) < 0 then '1) before issue date'
  #         when datediff(day, ${issued_time}, ${paid_time}) < ${team.invoicereviewdays} then '2) early (during review period)'
  #         when datediff(day, ${issued_time}, ${paid_time}) = ${team.invoicereviewdays} then '3) on-time'
  #         else '4) late (review period ended)'
  #       end ;;
  # }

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
    sql: case when ${is_parent_invoice}=false then DATEDIFF('DAY', ${due_time}, ${processed_time}) > 0 end;;
    description: "Only relevant for child invoices."
  }

  dimension: is_processed_on_time {
    type: yesno
    sql: case when ${is_parent_invoice}=false then DATEDIFF('DAY', ${due_time}, ${processed_time}) <= 0 end;;
    description: "Only relevant for child invoices."
    hidden: yes
  }

  dimension: days_to_process_against_due_date {
    type: number
    sql: datediff(day, ${due_time}, ${processed_time}) ;;
    description: "The difference between processed_at and due_date in days (i.e., negative integer means invoice was processed before due date)."
  }

  dimension: is_automated {
    group_label: "»Parent invoice dimensions"
    type: yesno
    sql: case when (${automation_rule_id} > 0 or ${automation_rule_id} = -202) then true else false end ;;
    description: "Automation_rule_id > 0 or -202"
  }

  dimension_group: between_created_and_processed {
    group_label: "Processing Times"
    type: duration
    intervals: [minute, hour, day, week, month, year]
    sql_start: ${created_raw} ;;
    sql_end: ${processed_raw} ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      invoice_id,
      admin_dash_link,
      due_date,
      netx_type,
      issued_date,
      money_received_date,
      paid_date,
      type,
      status,
      amount_usd]
  }

  set: invoice_error_remediation_detail {
    fields: [
      invoice_id,
      organization_id,
      admin_dash_link,
      fact_contracts.admin_dash_link,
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
    description: "Count of failed invoices"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [status: "failed"]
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
    type: count_distinct
    sql: ${invoice_id};;
    filters: [is_automated: "yes"]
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

  measure: count_organizations {
    description: "Distinct count of organization_id"
    type: count_distinct
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_clients {
    description: "Distinct count of client_profile_id"
    type: count_distinct
    sql: ${client_profile_id};;
    drill_fields: [detail*]
  }

  measure: count_transactions {
    description: "Distinct count of transaction_id"
    type: count_distinct
    sql:  ${transaction_id};;
    drill_fields: [detail*]
  }

  measure: count_adjusted_invoices {
    description: "Distinct count of invoices when is_adjusted = Yes"
    type: count_distinct
    filters: [is_adjusted: "Yes"]
    sql:case when ${is_adjusted} = 'Yes' then ${invoice_id} end;;
    drill_fields: [detail*]
  }

  measure: count_on_time_netx_invoices {
    description: "Distinct count of invoices when money_received_time < due_date_time"
    type: count_distinct
    sql: case when ${money_received_time} < ${due_date} then ${invoice_id} end ;;
    filters: [is_net_payment_terms: "true", status: "paid"]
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
    sql: case when ${money_received_time} < ${due_date} then ${amount_usd} end ;;
    filters: [is_net_payment_terms: "true", status: "paid"]
  }

  measure: average_days_past_due_date {
    type: average
    value_format: "0.00"
    sql:  datediff('day', ${due_time}, ${money_received_time}) ;;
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

  measure: pct_not_failed_invoices {
    group_label: "»Parent invoice measures"
    type: number
    sql: 1 - DIV0(${count_failed}, ${count});;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "% of not failed invoices"
  }

  measure: pct_automated_invoices {
    group_label: "»Parent invoice measures"
    type: number
    sql: DIV0(${count_automated}, ${count});;
    drill_fields: [detail*]
    value_format_name: percent_1
    description: "% of paid parent invoices that automated"
  }

###############################################
# Invoice Component Breakdown by Typ Measures #
###############################################

  measure: sum_total_deel_fees_local_currency {
    description: "Sum of total_deel_fees_local_currency"
    type: sum
    group_label: "Invoice Component Breakdown by Type"
    sql: ${TABLE}."TOTAL_DEEL_FEES_LOCAL_CURRENCY" ;;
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

  measure: sum_amount_overdue_more_30d {
    type: sum
    sql: ${amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: usd
    filters: [days_past_due_date: ">30"]
    group_label: "Credit Control measures"
    description: "The amount of overdue invoices >30 days"
  }

  measure: pct_amount_overdue_more_30d {
    type:  number
    sql: ${sum_amount_overdue_more_30d}/${sum_amount_usd};;
    drill_fields: [detail*]
    value_format_name: percent_1
    group_label: "Credit Control measures"
    description: "% of amount of overdue invoices >30 days out of total invoices amount"
  }

  measure: avg_time_to_processed_minutes {
    label: "Avg Time to Processed (min)"
    group_label: "Processing times"
    type: average
    sql: ${minutes_between_created_and_processed} ;;
    value_format_name: decimal_1
    description: "Avg Time to Process (min) - time between created and Processed"
  }

  measure: avg_time_to_processed_hours {
    label: "Avg Time to Processed (hs)"
    group_label: "Processing times"
    type: average
    sql: ${hours_between_created_and_processed} ;;
    value_format_name: decimal_1
    description: "Avg Time to Process (hrs) - time between created and Processed"
  }
}

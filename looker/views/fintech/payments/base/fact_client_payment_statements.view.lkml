view: fact_client_payment_statements {
  sql_table_name:
   -- if dev -- dev_analytics.fintech.fact_client_payment_statements
   -- if prod -- analytics.fintech.fact_client_payment_statements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Elia Ficapal ;;
## Created date:04/03/25;;
## Updated date:04/03/25;;
## Description:'Payment Statements model, currently only used for reconciliations dashboard for payment ops';;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: payment_statement_id {
      primary_key: yes
      type: string
      group_label: "IDs"
      sql: ${TABLE}.payment_statement_id ;;
      description: "Unique key of the model"
    }

    dimension: team_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.team_id ;;
      description: "reference to the team related to the payment statement when a client is paying for a single team, when this column is null it means it is a payment for multiple teams, used mostly to keep track of per team autopay statements"
    }

    dimension: organization_id {
      type: number
      group_label: "IDs"
      sql: ${TABLE}.organization_id ;;
      description: "reference to the organization related to the payment statement"
    }

    dimension: payment_type {
      type: string
      sql: ${TABLE}.payment_type ;;
      description: "type of the payment statement, when MASS_PAY type is set, it means the client initiated the payment manually through the UI, when AUTOPAY value is set, it means the payment statement was created automatically by the system"
    }

    dimension: payment_currency {
      type: string
      sql: ${TABLE}.payment_currency ;;
      description: "currency used for the payment"
    }

    dimension: payment_method {
      type: string
      sql: ${TABLE}.payment_method ;;
      description: "TBD"
    }

    dimension: reconciliation_status {
      type: string
      sql: ${TABLE}.reconciliation_status ;;
      description: "Represents the reconciliation status of the payment statement"
    }

    dimension: status {
      type: string
      sql: ${TABLE}.status ;;
      description: "payment statement status:
      pending - quote mode, waiting for client to initiate payment,
      preprocessing - in the middle of payment process
      processing - payment initiated,
      paid - payment received,
      cancelled - cancelled payment
      failed - failed payment
      awaiting_payment - payment statement was auto generated for new flow;"
    }

    dimension: actual_amount_paid {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.actual_amount_paid ;;
      description: "amount received in the payment currency after an adjustment"
    }

    dimension: payment_processing_fee {
      group_label: "Local Currency Fee"
      type: number
      sql: ${TABLE}.payment_processing_fee ;;
      description: "payment processing fee, value changes depending on the payment method used"
    }

    dimension: allocated_amount {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.allocated_amount ;;
      description: "TBD"
    }

    dimension: payment_amount_due {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.payment_amount_due ;;
      description: "the amount the client is left to pay after any applicable deduction (example client balance, fee credits, etc)"
    }

    dimension: payment_amount {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.payment_amount ;;
      description: "payment amount in the payment currency"
    }

    dimension: fee_credit_applied {
      group_label: "Local Currency Fee"
      type: number
      sql: ${TABLE}.fee_credit_applied ;;
      description: "the fee credit used to pay for the statement in payment currency"
    }

    dimension: amount {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.amount ;;
      description: "total amount of the payment statement in the payment currency using market rates"
    }

    dimension: reconciled_amount {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.reconciled_amount ;;
      description: "Real reconciled amount of the payment statement, sum of all the related payment transactions."
    }

    dimension: payment_balance_amount {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.payment_balance_amount ;;
      description: "the amount that was used from the clients balance"
    }

    dimension: deel_fee {
      group_label: "Local Currency Fee"
      type: number
      sql: ${TABLE}.deel_fee ;;
      description: "total of deel percentage fees in the payment statement"
    }

    dimension: exchange_fee {
      group_label: "Local Currency Fee"
      type: number
      sql: ${TABLE}.exchange_fee ;;
      description: "total exchange fee for the payment statement, is the sum of the exchange fee on each payment invoice exchange fee"
    }

    dimension: fx_exchange_fee_payment_currency {
      group_label: "Local Currency Fee"
      type: number
      sql: ${TABLE}.fx_exchange_fee_payment_currency ;;
      description: "Exchange rate for the payment currency"
    }

    dimension: ps_payment_currency_rate {
      type: number
      sql: ${TABLE}.ps_payment_currency_rate ;;
      description: "Rate for the payment currency, as included in the rates column"
    }

    dimension: ps_fx_risk {
      type: number
      sql: ${TABLE}.ps_fx_risk ;;
      description: "Risk in the payment statement, as included in the risks column"
    }

    dimension: payment_conversion_rate {
      type: number
      sql: ${TABLE}.payment_conversion_rate ;;
      description: "Currency conversion rate for the payment"
    }

    dimension: payment_amount_usd {
      group_label: "USD Amount"
      type: number
      sql: ${TABLE}.payment_amount_usd ;;
      value_format_name: usd
      description: "Payment amount in USD"
    }

    dimension: payment_amount_due_usd {
      group_label: "USD Amount"
      type: number
      sql: ${TABLE}.payment_amount_due_usd ;;
      value_format_name: usd
      description: "Payment amount due in USD"
    }

    dimension: reconciled_amount_usd {
      group_label: "USD Amount"
      type: number
      sql: ${TABLE}.reconciled_amount_usd ;;
      value_format_name: usd
      description: "Reconciled amount in USD"
    }

    dimension: fx_exchange_fee_usd {
      group_label: "USD Fee"
      type: number
      sql: ${TABLE}.fx_exchange_fee_usd ;;
      value_format_name: usd
      description: "Exchange fee value to USD"
    }

    dimension: payment_adjustment_amount {
      group_label: "Local Currency Amount"
      type: number
      sql: ${TABLE}.payment_adjustment_amount ;;
      description: "Amount of the payment adjustment"
    }

    dimension: payment_adjustment_amount_usd {
      group_label: "USD Amount"
      type: number
      sql: ${TABLE}.payment_adjustment_amount_usd ;;
      value_format_name: usd
      description: "Amount of the payment adjustment in USD"
    }

    dimension: is_org_to_be_allocated_since_2024 {
      type: yesno
      sql: ${TABLE}.is_org_to_be_allocated_since_2024 ;;
      description: "True if the org hast at least 1 payment transaction such that: payment_type = client_payment, allocation_status in
      ('UNALLOCATED', 'PARTIALLY_ALLOCATED') and payment transaction created after 2024. Given a org, it will have the same value in all the rows"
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
      description: "TBD"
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
      description: "timestamp when client cancelled invoice"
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
      description: "timestamp when Deel received actual payment"
    }

    dimension_group: processing {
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
      sql: ${TABLE}.processing_at ;;
      description: "timestamp when payment statement was moved to processing"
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
      description: "TBD"
    }

    dimension_group: payment_approved {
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
      sql: ${TABLE}.payment_approved_at ;;
      description: "date when the payment was approved to allow release of funds, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status"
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
      description: "timestamp when payment statement was moved to paid"
    }

#}

  }

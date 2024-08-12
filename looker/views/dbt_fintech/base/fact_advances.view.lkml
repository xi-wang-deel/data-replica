view: fact_advances {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_fintech.fact_advances
    -- if prod -- analytics.dbt_fintech.fact_advances
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 03/14/24
## Updated date: 04/10/24
## Description: Table which stores all Deel Advance requests and their current status.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      advance_id,
      contract_id,
      contractor_id,
      created_time,
      pending_time,
      updated_time,
      agreed_time,
      approved_time,
      settled_time,
      declined_time,
      status,
      due_time,
      advance_amount_usd,
      discount_amount_usd,
      discount_rate,
      purchased_amount_usd
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: advance_id {
    group_label: "1) Advance Details"
    type: number
    primary_key: yes
    sql: ${TABLE}.advance_id ;;
    description: "Primary key"
  }

  dimension: root_advance_id {
    group_label: "1) Advance Details"
    type: number
    sql: ${TABLE}.root_advance_id ;;
    description: "Id of root advance in the advances chain (e.g. when user has multiple active advances)
    The root advance is the first created in a given advance cycle. Subsequent advances created in the same cycle constitute the advance chain for that original root advance.
    Each of the subsequent advances in a chain behave exactly like any other advance. The main thing about chains is that all the advances in the chain will share the same limit until the next cycle. So the sum of what amount the user can take in advance(s) in a given cycle is always under the calculated limit, be it through a single advance of a chain of X smaller ones.
    Repayment-wise though, each advance in a chain is independent at the money flow level - if a client payment comes in we will try to repay all outstanding advances in the chain. Thus, you will then find separate repayment transactions for each advance in `public.transaction`"
  }

  dimension: contract_id {
    hidden: yes # hidden because in exists in contracts view
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "References public.contract.id"
  }

  dimension: contractor_id {
    type: number
    hidden: yes # hidden because in exists in contracts view
    sql: ${TABLE}.contractor_id ;;
    description: "References public.profile.id where profile_type = 'contractor'"
  }

  dimension: status {
    group_label: "2) Statuses"
    type: string
    sql: ${TABLE}.status ;;
    description: "Advance status: new, pending, declined, active, overdue, lost, paid

    * new:
    Every time an IC opens advance page we create an advance in status new.
    Every time IC changes amount on the screen, we create a new advance with status new.
    The next status could be active, and it means the IC took the advance.
    The old advance gets deleted in postgres. Even when changing to active we re-create the advance, so there is always a new ID involved.

    Thus, there is always a max of 1 row per IC with status = new.
    * pending: before advance gets approved
    * declined: advance gets rejected for some reason - usually manually in Admin
    * active: current outstanding advance
    * overdue: advance has passed its due date
    * lost: overdue for some time, and for which we want to give up. This status is never set in the backend code. This status is treated as overdue in all code automations, and updating to lost is left to ops either manually or through ad-hoc cleanup scripting.
    * paid: advance fully paid with fees"
  }

  dimension: limit_version {
    group_label: "1) Advance Details"
    type: string
    sql: ${TABLE}.limit_version ;;
    description: "Version of the limit calculation strategy used"
  }

  dimension: tos_version {
    group_label: "1) Advance Details"
    type: string
    sql: ${TABLE}.tos_version ;;
    description: "Version of the terms of service the user accepted to request the Advance"
  }

  dimension: advance_amount_bucket {
    group_label: "4) Buckets and Groups"
    type: string
    sql: ${TABLE}.advance_amount_bucket ;;
    description: "Advance amount bucket category"
  }

  dimension: origin {
    group_label: "1) Advance Details"
    type: string
    sql: ${TABLE}.origin ;;
    description: "Origin identifier of creation"
  }

  dimension: out_of_limit_bucket {
    group_label: "4) Buckets and Groups"
    type: string
    sql: ${TABLE}.out_of_limit_bucket ;;
    description: "The share of taken advance limit (advance_amount/limit_amount) grouped in buckets:
    1. <25%
    2. 25-49%
    3. 50-74%
    4. 75-99%
    5. 100%"
  }

  dimension: created_date_category {
    group_label: "4) Buckets and Groups"
    type: string
    sql: ${TABLE}.created_date_category ;;
    description: "Advance created timestamp category. 30+ days or the created date (Column for back-office cleanliness dashboard)."
  }

  dimension: custom_status {
    group_label: "2) Statuses"
    type: string
    sql: ${TABLE}.custom_status ;;
    description: "Custom status logic for the advances dashboard requested in dr-9097"
  }

  dimension: exchange_currency {
    group_label: "1) Advance Details"
    type: string
    sql: ${TABLE}.exchange_currency ;;
    description: "Target currency for amount exchange from USD"
  }

  dimension: advance_amount_usd {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.advance_amount_usd ;;
    description: "Total the user would like to borrow in contract's currency, converted to USD."
  }

  dimension: advance_amount_lc {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.advance_amount_lc ;;
    description: "Total the user would like to borrow in contract's currency."
  }

  dimension: discount_amount_usd {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.discount_amount_usd ;;
    description: "Total cost of the advance for the user in USD"
  }

  dimension: discount_rate {
    group_label: "1) Advance Details"
    type: number
    sql: ${TABLE}.discount_rate ;;
    description: "Rate of cost of the advance"
  }

  dimension: purchased_amount_usd {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.purchased_amount_usd ;;
    description: "Total amount the user has to repay in USD"
  }

  dimension: limit_amount {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.limit_amount ;;
    description: "maximum advance amount that was available at the moment of request"
  }

  dimension: out_of_limit_pct {
    hidden: yes # we have out of limit group that is used in all charts
    type: string
    sql: ${TABLE}.out_of_limit_pct ;;
    description: "Advance_amount divided by limit_amount"
  }

  dimension: days_until_due {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.days_until_due ;;
    description: "Days until the advance is due to be repaid (can be negative, as in overdue)"
  }

  dimension: approved_advance_index {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.approved_advance_index ;;
    description: "Index of approved advances or advances with status not equal to declined/new over contractor_id ordered by approved_at ascending"
  }

  dimension: paid_advance_index {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.paid_advance_index ;;
    description: "Index of paid advances or advances with status not equal to declined/new and advance amount > [$]50 and discount amount > [$]0 over contractor_id ordered by approved_at ascending"
  }

  dimension: days_to_repay_against_due_date {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.days_to_repay_against_due_date ;;
    description: "Days until the advance gets fully repaid after due date"
  }

  dimension: days_to_repay_against_withdrawn_date {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.days_to_repay_against_withdrawn_date ;;
    description: "Days until the advance gets fully repaid after withdrawn date"
  }

  dimension: repayment_amount_usd {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.repayment_amount_usd ;;
    description: "Total repayment amount via transactions"
  }

  dimension: repayments_count {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.repayments_count ;;
    description: "Number of repayments via transactions"
  }

  dimension: external_repayment_amount {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.external_repayment_amount ;;
    description: "Total external repayment amount via repayments table"
  }

  dimension: external_repayments_count {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.external_repayments_count ;;
    description: "Number of external repayments via repayments table"
  }

  dimension: internal_repayment_amount {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.internal_repayment_amount ;;
    description: "Total internal repayment amount via repayments table"
  }

  dimension: internal_repayments_count {
    group_label: "3) Amounts and Counts"
    type: number
    sql: ${TABLE}.internal_repayments_count ;;
    description: "Number of internal repayments via repayments table"
  }

  dimension: fx_revenue_usd {
    group_label: "3) Amounts and Counts"
    type: string
    sql: ${TABLE}.fx_revenue_usd ;;
    description: "Amount of fx revenue generated by advance repayment"
  }

  dimension: exchange_amount {
    group_label: "3) Amounts and Counts"
    type: string
    sql: ${TABLE}.exchange_amount ;;
    description: "Amount after exchange from USD into target currency"
  }

  dimension: exchange_rate {
    group_label: "1) Advance Details"
    type: string
    sql: ${TABLE}.exchange_rate ;;
    description: "Exchange rate from USD to target currency"
  }

  dimension: is_overdue_for_over_2_days {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue_for_over_2_days ;;
    description: "Whether or not the advance is overdue over some defined grace period"
  }

  dimension: has_been_overdue {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.has_been_overdue ;;
    description: "Whether or not the advance has ever been overdue"
  }

  dimension: has_been_paid {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.has_been_paid ;;
    description: "Whether or not the advance has been paid (settled)"
  }

  dimension: is_paid_within_grace_period {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.is_paid_within_grace_period ;;
    description: "Whether or not the advance was paid within the grace period"
  }

  dimension: is_within_grace_period {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.is_within_grace_period ;;
    description: "Whether or not the advance is settled or still within the grace period"
  }

  dimension: is_new_advance_user {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.is_new_advance_user ;;
    description: "True for the first approved advance for contractor_id"
  }

  dimension: is_new_paying_advance_user {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.is_new_paying_advance_user ;;
    description: "True for the first approved advance where advance amount > [$]50 and discount amount > [$]0 for contractor_id"
  }

  dimension: is_first_advance_touch {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.is_first_advance_touch ;;
    description: "True for the first advance touch for contractor_id, i.e. first advance record we have in the data.
    This includes all advance statuses, including advances with status = new."
  }

  dimension: is_repaid_with_failed_invoice {
    group_label: "5) Booleans"
    type: yesno
    sql: ${TABLE}.is_repaid_with_failed_invoice ;;
    description: "True if the advance was at least partly settled by an incoming payment that didn't make it in the end (e.g., the invoice failed)"
  }

  dimension: settled_or_current_date {
    type: date
    sql: ${TABLE}.settled_or_current_date ;;
    description: "When the advance was first settled or the current date - whichever comes first"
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
    description: "Timestamp when the advance record was created"
  }

  dimension_group: pending {
    group_label: "6) Other Dates and Timestamps"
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
    sql: ${TABLE}.pending_at ;;
    description: "Timestamp when advance sent to review"
  }

  dimension_group: updated {
    group_label: "6) Other Dates and Timestamps"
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
    description: "Timestamp when the advance record was last updated"
  }

  dimension_group: agreed {
    group_label: "6) Other Dates and Timestamps"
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
    sql: ${TABLE}.agreed_at ;;
    description: "Timestamp when contractor agreed advance contract"
  }

  dimension_group: approved {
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
    sql: ${TABLE}.approved_at ;;
    description: "Timestamp when advance approved"
  }

  dimension_group: settled {
    group_label: "6) Other Dates and Timestamps"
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
    sql: ${TABLE}.settled_at ;;
    description: "Timestamp when advance is settled"
  }

  dimension_group: declined {
    group_label: "6) Other Dates and Timestamps"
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
    sql: ${TABLE}.declined_at ;;
    description: "Timestamp when advance is declined"
  }

  dimension_group: due {
    group_label: "6) Other Dates and Timestamps"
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
    description: "Timestamp when advance should be repaid"
  }

  dimension_group: first_overdue {
    group_label: "6) Other Dates and Timestamps"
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
    sql: ${TABLE}.first_overdue_at ;;
    description: "Timestamp when the advance was first overdue"
  }

  dimension_group: first_settled {
    group_label: "6) Other Dates and Timestamps"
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
    sql: ${TABLE}.first_settled_at ;;
    description: "Timestamp when the advance was first settled"
  }

  dimension_group: withdrawn {
    group_label: "6) Other Dates and Timestamps"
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
    sql: ${TABLE}.withdrawn_at ;;
    description: "Timestamp of the advance withdrawal transaction"
  }

  dimension: failed_transaction_ids {
    group_label: "1) Advance Details"
    type: string
    sql: ${TABLE}.failed_transaction_ids ;;
    description: "List of IDs of the failed invoices that were supposed to settle (at least partly) the advance"
  }

  dimension: failed_invoice_ids {
    group_label: "1) Advance Details"
    type: string
    sql: ${TABLE}.failed_invoice_ids ;;
    description: "List of IDs of the failed transactions that were supposed to settle (at least partly) the advance"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    group_label: "1) General Measures"
    type: count
  }

#}

  }

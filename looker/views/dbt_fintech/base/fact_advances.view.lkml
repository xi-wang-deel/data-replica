view: fact_advances {
  sql_table_name: dbt_fintech.fact_advances ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 03/14/24
## Updated date: 03/14/24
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
      advance_amount,
      discount_amount,
      discount_rate,
      purchased_amount
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: advance_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.advance_id ;;
    description: "Primary key"
  }

  dimension: root_advance_id {
    type: number
    sql: ${TABLE}.root_advance_id ;;
    description: "Id of root advance in the advances chain (e.g. when user has multiple active advances)
    The root advance is the first created in a given advance cycle. Subsequent advances created in the same cycle constitute the advance chain for that original root advance.
    Each of the subsequent advances in a chain behave exactly like any other advance. The main thing about chains is that all the advances in the chain will share the same limit until the next cycle. So the sum of what amount the user can take in advance(s) in a given cycle is always under the calculated limit, be it through a single advance of a chain of X smaller ones.
    Repayment-wise though, each advance in a chain is independent at the money flow level - if a client payment comes in we will try to repay all outstanding advances in the chain. Thus, you will then find separate repayment transactions for each advance in `public.transaction`"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "References public.contract.id"
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}.contractor_id ;;
    description: "References public.profile.id where profile_type = 'contractor'"
  }

  dimension: automation_rule_id {
    type: number
    sql: ${TABLE}.automation_rule_id ;;
    description: "References public.automationrules.id"
  }

  dimension: status {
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

  dimension: approval_required_reason {
    type: string
    sql: ${TABLE}.approval_required_reason ;;
    description: "Eeason that manual approval is required"
  }

  dimension: limit_version {
    type: string
    sql: ${TABLE}.limit_version ;;
    description: "Version of the limit calculation strategy used"
  }

  dimension: tos_version {
    type: string
    sql: ${TABLE}.tos_version ;;
    description: "Version of the terms of service the user accepted to request the Advance"
  }

  dimension: approval_type {
    type: string
    sql: ${TABLE}.approval_type ;;
    description: "Type of approval: automatic or manual"
  }

  dimension: advance_amount_bucket {
    type: string
    sql: ${TABLE}.advance_amount_bucket ;;
    description: "Advance amount bucket category
    Advance amounts are bucketed into:
    1. 0-50
    2. 51-500
    3. 501-1000
    4. 1001-2500
    5. 2501-5000
    7. 5000+"
  }

  dimension: out_of_limit_bucket {
    type: string
    sql: ${TABLE}.out_of_limit_bucket ;;
    description: "Out of limit pct bucket category
    Bucketed into:
    1. <25%
    2. 25-49%
    3. 50-74%
    4. 75-99%
    5. 100%"
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}.created_date_category ;;
    description: "Advance created timestamp category. 30+ days or the created date."
  }

  dimension: custom_status {
    type: string
    sql: ${TABLE}.custom_status ;;
    description: "Custom status logic for the advances dashboard requested in dr-9097"
  }

  dimension: exchange_currency {
    type: string
    sql: ${TABLE}.exchange_currency ;;
    description: "Target currency for amount exchange from USD"
  }

  dimension: advance_amount {
    type: string
    sql: ${TABLE}.advance_amount ;;
    description: "Total the user would like to borrow in contract's currency"
  }

  dimension: discount_amount {
    type: string
    sql: ${TABLE}.discount_amount ;;
    description: "Total cost of the advance for the user in contract's currency"
  }

  dimension: discount_rate {
    type: string
    sql: ${TABLE}.discount_rate ;;
    description: "Rate of cost of the advance"
  }

  dimension: purchased_amount {
    type: string
    sql: ${TABLE}.purchased_amount ;;
    description: "Total amount the user has to repay in contract's currency"
  }

  dimension: limit_amount {
    type: number
    sql: ${TABLE}.limit_amount ;;
    description: "maximum advance amount that was available at the moment of request"
  }

  dimension: out_of_limit_pct {
    type: string
    sql: ${TABLE}.out_of_limit_pct ;;
    description: "Advance_amount divided by limit_amount"
  }

  dimension: days_until_due {
    type: number
    sql: ${TABLE}.days_until_due ;;
    description: "Days until the advance is due to be repaid (can be negative, as in overdue)"
  }

  dimension: approved_advance_index {
    type: number
    sql: ${TABLE}.approved_advance_index ;;
    description: "Index of approved advances or advances with status not equal to declined/new over contractor_id ordered by approved_at ascending"
  }

  dimension: paid_advance_index {
    type: number
    sql: ${TABLE}.paid_advance_index ;;
    description: "Index of paid advances or advances with status not equal to declined/new and advance amount > [$]50 and discount amount > [$]0 over contractor_id ordered by approved_at ascending"
  }

  dimension: days_to_repay_against_due_date {
    type: number
    sql: ${TABLE}.days_to_repay_against_due_date ;;
    description: "Days until the advance gets fully repaid after due date"
  }

  dimension: days_to_repay_against_withdrawn_date {
    type: number
    sql: ${TABLE}.days_to_repay_against_withdrawn_date ;;
    description: "Days until the advance gets fully repaid after withdrawn date"
  }

  dimension: repayment_amount {
    type: number
    sql: ${TABLE}.repayment_amount ;;
    description: "Total repayment amount via transactions"
  }

  dimension: repayments_count {
    type: number
    sql: ${TABLE}.repayments_count ;;
    description: "Number of repayments via transactions"
  }

  dimension: external_repayment_amount {
    type: number
    sql: ${TABLE}.external_repayment_amount ;;
    description: "Total external repayment amount via repayments table"
  }

  dimension: external_repayments_count {
    type: number
    sql: ${TABLE}.external_repayments_count ;;
    description: "Number of external repayments via repayments table"
  }

  dimension: internal_repayment_amount {
    type: number
    sql: ${TABLE}.internal_repayment_amount ;;
    description: "Total internal repayment amount via repayments table"
  }

  dimension: internal_repayments_count {
    type: number
    sql: ${TABLE}.internal_repayments_count ;;
    description: "Number of internal repayments via repayments table"
  }

  dimension: fx_revenue_usd {
    type: string
    sql: ${TABLE}.fx_revenue_usd ;;
    description: "Amount of fx revenue generated by advance"
  }

  dimension: exchange_amount {
    type: string
    sql: ${TABLE}.exchange_amount ;;
    description: "Amount after exchange from USD into target currency"
  }

  dimension: exchange_rate {
    type: string
    sql: ${TABLE}.exchange_rate ;;
    description: "Exchange rate from USD to target currency"
  }

  dimension: is_overdue_for_over_2_days {
    type: yesno
    sql: ${TABLE}.is_overdue_for_over_2_days ;;
    description: "Whether or not the advance is overdue over some defined grace period"
  }

  dimension: has_been_overdue {
    type: yesno
    sql: ${TABLE}.has_been_overdue ;;
    description: "Whether or not the advance has ever been overdue"
  }

  dimension: has_been_paid {
    type: yesno
    sql: ${TABLE}.has_been_paid ;;
    description: "Whether or not the advance has been paid (settled)"
  }

  dimension: is_paid_within_grace_period {
    type: yesno
    sql: ${TABLE}.is_paid_within_grace_period ;;
    description: "Whether or not the advance was paid within the grace period"
  }

  dimension: is_within_grace_period {
    type: yesno
    sql: ${TABLE}.is_within_grace_period ;;
    description: "Whether or not the advance is settled or still within the grace period"
  }

  dimension: is_new_advance_user {
    type: yesno
    sql: ${TABLE}.is_new_advance_user ;;
    description: "True for the first approved advance for contractor_id"
  }

  dimension: is_new_paying_advance_user {
    type: yesno
    sql: ${TABLE}.is_new_paying_advance_user ;;
    description: "True for the first approved advance where advance amount > [$]50 and discount amount > [$]0 for contractor_id"
  }

  dimension: is_first_advance_touch {
    type: yesno
    sql: ${TABLE}.is_first_advance_touch ;;
    description: "True for the first advance touch for contractor_id, i.e. first advance record we have in the data.
    This includes all advance statuses, including advances with status = new."
  }

  dimension: is_repaid_with_failed_invoice {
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

  dimension_group: first_settled_at {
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
    type: string
    sql: ${TABLE}.failed_transaction_ids ;;
    description: "List of IDs of the failed invoices that were supposed to settle (at least partly) the advance"
  }

  dimension: failed_invoice_ids {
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
    type: count
  }

#}

}

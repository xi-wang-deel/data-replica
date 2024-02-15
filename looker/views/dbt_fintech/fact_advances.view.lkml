view: fact_advances {
  sql_table_name: "DBT_FINTECH"."FACT_ADVANCES" ;;
  drill_fields: [advance_id]

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: advance_id {
    type: number
    sql: ${TABLE}."ADVANCE_ID" ;;
    primary_key: yes
  }

  dimension: root_advance_id {
    type: number
    sql: ${TABLE}."ROOT_ADVANCE_ID" ;;
    description: "Id of root advance in the advances chain"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Link to fact_contracts."
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_ID" ;;
    description: "Link to dim_contractors."
  }

  dimension: automation_rule_id {
    type: number
    sql: ${TABLE}."AUTOMATION_RULE_ID" ;;
    description: "Foreign key into AutomationRules table"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: pending_at {
    type: time
    sql: ${TABLE}."PENDING_AT" ;;
  }

  dimension_group: updated_at {
    type: time
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: agreed_at {
    type: time
    sql: ${TABLE}."AGREED_AT" ;;
  }

  dimension_group: approved_at {
    type: time
    sql: ${TABLE}."APPROVED_AT" ;;
  }

  dimension_group: settled_at {
    type: time
    sql: ${TABLE}."SETTLED_AT" ;;
  }

  dimension_group: declined_at {
    type: time
    sql: ${TABLE}."DECLINED_AT" ;;
  }

  dimension_group: first_overdue_at {
    type: time
    sql: ${TABLE}."FIRST_OVERDUE_AT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: is_within_grace_period {
    type: yesno
    sql: ${TABLE}."IS_WITHIN_GRACE_PERIOD";;
    description: "Advances that ARE or NOT exceeding 14 days grace period since its due date (excluding new and declined advances)"
  }

  dimension: is_new_advance_user {
    type: yesno
    sql: ${TABLE}."IS_NEW_ADVANCE_USER";;
    description: "True for the first approved advance for contractor_id."
  }

  dimension: is_new_paying_advance_user {
    type: yesno
    sql: ${TABLE}."IS_NEW_PAYING_ADVANCE_USER";;
    description: "True for the first approved advance where advance amount > $50 and discount amount > $0 for contractor_id."
  }

  dimension: is_first_advance_touch {
    type: yesno
    sql: ${TABLE}."IS_FIRST_ADVANCE_TOUCH";;
    description: "True for the first advance touch for contractor_id, i.e. first advance record we have in the data. This includes all advance statuses, including new."
  }

  dimension: is_repaid_with_failed_invoice {
    type: yesno
    sql: ${TABLE}."IS_REPAID_WITH_FAILED_INVOICE";;
    description: "True if the advance was at least partly settled by an incoming payment that didn't make it in the end (e.g., the invoice failed)."
  }

  dimension: has_been_overdue {
    type: yesno
    sql: ${TABLE}."HAS_BEEN_OVERDUE";;
    description: "True if the advance was ever overdue."
  }

  dimension: approval_type {
    type: string
    sql: ${TABLE}."APPROVAL_TYPE" ;;
    description: "Auto-approved or manual."
  }

  dimension: approval_required_reason {
    type: string
    sql: ${TABLE}."APPROVAL_REQUIRED_REASON" ;;
    description: "Reason that manual approval is required"
  }

  dimension_group: due_date {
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
    sql: ${TABLE}."DUE_DATE" ;;
  }

  dimension: days_to_repay_against_due_date {
    type: number
    sql: ${TABLE}."DAYS_TO_REPAY_AGAINST_DUE_DATE" ;;
    description: "Number of days that can be negative (advance is repaid before due date) or positive (advance repaid after due date)."
  }

  dimension: days_to_repay_against_withdrawn_date {
    type: number
    sql: ${TABLE}."DAYS_TO_REPAY_AGAINST_WITHDRAWN_DATE" ;;
    description: "Number of days until the advance gets fully repaid after withdrawn date."
  }

  dimension: advance_amount {
    type: number
    sql: ${TABLE}."ADVANCE_AMOUNT" ;;
    description: "Amount requested to advance."
  }

  dimension: discount_amount {
    type: number
    sql: ${TABLE}."DISCOUNT_AMOUNT" ;;
    description: "Cost to advance user in USD."
  }

  dimension: approved_advance_index {
    type: number
    sql: ${TABLE}."APPROVED_ADVANCE_INDEX" ;;
    description: "Index of approved advances or advances with status not equal to declined/new over contractor_id ordered by approved_at ascending."
  }

  dimension: paid_advance_index {
    type: number
    sql: ${TABLE}."PAID_ADVANCE_INDEX" ;;
    description: "Index of paid advances or advances with status not equal to declined/new and advance amount > $50 and discount amount > $0 over contractor_id ordered by approved_at ascending."
  }

  dimension: discount_rate {
    type: number
    sql: ${TABLE}."DISCOUNT_RATE" ;;
    description: "Percentage cost to advance user."
  }

  dimension: purchased_amount {
    type: number
    sql: ${TABLE}."PURCHASED_AMOUNT" ;;
    description: "Total to repay (advance amount + cost)."
  }

  dimension: repayment_amount {
    type: number
    sql: coalesce(${TABLE}."REPAYMENT_AMOUNT", 0) ;;
    description: "Amount repaid to date."
  }

  dimension: fx_revenue_usd {
    type: number
    sql: coalesce(${TABLE}."FX_REVENUE_USD", 0) ;;
    description: "Amount of fx revenue."
  }

  dimension: external_repayments_count {
    type: number
    sql: coalesce(${TABLE}."EXTERNAL_REPAYMENTS_COUNT", 0) ;;
    description: "The number of external repayments."
  }

  dimension: internal_repayments_count {
    type: number
    sql: coalesce(${TABLE}."INTERNAL_REPAYMENTS_COUNT", 0) ;;
    description: "The number of internal repayments."
  }

  dimension: external_repayment_amount {
    type: number
    sql: coalesce(${TABLE}."EXTERNAL_REPAYMENT_AMOUNT", 0) ;;
    description: "Amount of external repayments."
  }

  dimension: internal_repayment_amount {
    type: number
    sql: coalesce(${TABLE}."INTERNAL_REPAYMENT_AMOUNT", 0) ;;
    description: "Amount of internal repayments."
  }

  dimension: days_until_due {
    type: number
    sql: ${TABLE}."DAYS_UNTIL_DUE" ;;
  }

  dimension: advance_amount_bucket {
    type: string
    sql: ${TABLE}."ADVANCE_AMOUNT_BUCKET" ;;
    description: "Buckets based on advance amount from 0-50, 51-500, 501-1000, 1001-2000, 2001-5000, 5000+"
  }

  dimension: discount_amount_bucket {
    type: string
    sql: case when ${discount_amount} = 0 then '1. 0'
              when ${discount_amount} <= 10 then '2. 0-10'
              when ${discount_amount} > 10 then '3. >10' end;;
    description: "Buckets based on discount advance amount from 0, 0-10, 10+"
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
  }

  dimension: limit_amount {
    type: number
    sql: ${TABLE}."LIMIT_AMOUNT" ;;
    description: "Maximum advance amount that was available at the moment of request"
  }

  dimension: limit_version {
    type: string
    sql: ${TABLE}."LIMIT_VERSION" ;;
    description: "Version of the limit calculation strategy used"
  }

  dimension: tos_version {
    type: string
    sql: ${TABLE}."TOS_VERSION" ;;
    description: "Version of the terms of service the user accepted to request the Advance"
  }

  dimension: failed_transaction_ids {
    type: string
    sql: ${TABLE}."FAILED_TRANSACTION_IDS" ;;
    description: "List of the associated transaction IDs that failed"
  }

  dimension: failed_invoice_ids {
    type: string
    sql: ${TABLE}."FAILED_INVOICE_IDS" ;;
    description: "List of the associated invoice IDs that failed"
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
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_at_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_at_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_at_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_at_quarter}
    END ;;
  }

  dimension: custom_status {
    type: string
    sql: ${TABLE}."CUSTOM_STATUS" ;;
    description: "Suppose the advance was approved and not declined. In that case, custom_status shows status = active —> in progress, the advance wasn't paid within 30 days after due_date —> overdue, the advance wasn't paid >30 days after due date —> probably lost, else it shows statuses like: active, paid, lost, not approved/declined."
  }

  dimension: out_of_limit_bucket {
    type: string
    label: "% of Advance Limit Taken Bucket"
    sql: ${TABLE}."OUT_OF_LIMIT_BUCKET" ;;
    description: "The percentage of advance limit taken in buckets."
  }

  dimension: exchange_currency {
    type: string
    sql: ${TABLE}."EXCHANGE_CURRENCY" ;;
    description: "Target currency for amount exchange from USD."
  }

  dimension: exchange_amount {
    type: number
    sql: ${TABLE}."EXCHANGE_AMOUNT" ;;
    description: "Amount after exchange from USD into target currency."
  }

  dimension: exchange_rate {
    type: number
    sql: ${TABLE}."EXCHANGE_RATE" ;;
    description: "Exchange rate from USD to target currency."
  }

  ######################
  # CUSTOM DIMENSIONS
  ######################

  dimension: grouped_status {
    type: string
    sql: case
          when ${status} = 'declined' then 'declined'
          when ${status} = 'paid' then 'settled'
          when ${status} = 'new' then 'new'
          else 'approved'
        end;;
  }

  dimension: approved_at_week_str {
    type: string
    sql: ${approved_at_week} ;;
  }

  dimension: days_in_overdue {
    type: number
    sql: case
          when ${has_been_overdue} = 'Yes' and ${status} = 'overdue' then datediff('day', ${first_overdue_at_time}, current_date())
          when ${has_been_overdue} = 'Yes' and ${status} = 'paid' then datediff('day', ${first_overdue_at_time} , ${settled_at_time})
        end ;;
  }

  ######################
  #  MEASURES
  ######################

  measure: count_advance_overdue {
    type: count_distinct
    sql:  ${advance_id} ;;
    filters: [status: "overdue"]
    drill_fields: [contractor_id, status]
  }

  measure: count_advance_lost {
    type: count_distinct
    sql:  ${advance_id} ;;
    filters: [status: "lost"]
    drill_fields: [contractor_id, status]
  }

  measure: count_advance_repaid {
    type: count_distinct
    sql:  ${advance_id} ;;
    filters: [status: "paid"]
    drill_fields: [contractor_id, status]
  }

  measure: count_advance_paid_late {
    type: count_distinct
    sql:  case when ${due_date_time} < ${settled_at_time} then ${advance_id} end ;;
    filters: [status: "paid"]
    drill_fields: [contractor_id, status]
  }

  measure: count_advance_is_within_grace_period {
    type: sum
    sql: case
          when ${is_within_grace_period} then 1
          else 0
        end;;
    drill_fields: [contractor_id, status]
  }

  measure: count_advance_not_repaid_outside_grace_period {
    type: count_distinct
    sql: case
          when ${status} not in ('paid','declined','new') then ${advance_id}
        end;;
    filters: [is_within_grace_period: "no"]
    drill_fields: [contractor_id, status]
  }

  measure: total_revenue_paid {
    type: sum
    sql:  ${discount_amount} ;;
    filters: [status: "paid"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [contractor_id, status]
  }

  measure: total_amount_is_within_grace_period {
    type: sum
    sql: case
          when ${is_within_grace_period} then ${advance_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [contractor_id, status]
  }

  measure: total_amount_not_repaid_outside_grace_period {
    type: sum
    sql: case
          when ${status} not in ('paid','declined','new') then ${advance_amount}
        end;;
    filters: [is_within_grace_period: "no"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [contractor_id, status]
  }

  measure: total_advance_amount_requested {
    type: sum
    sql: ${advance_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [contractor_id, status]
  }

  measure: approved {
    type: sum
    sql: case
          when ${status} not in ('new', 'declined') then 1
          else 0
        end;;
    drill_fields: [contractor_id, status]
  }

  measure: avg_amount {
    type: average
    value_format_name: decimal_2
    sql: ${advance_amount};;
    drill_fields: [contractor_id, status]
  }

  measure: total_exchange_amount {
    type: sum
    value_format_name: decimal_1
    sql: ${exchange_amount};;
    drill_fields: [contractor_id, status]
  }

  measure: distinct_users {
    type: count_distinct
    sql: ${contractor_id};;
    drill_fields: [contractor_id, status]
  }

  measure: count_auto_approvals {
    type: sum
    sql: case
          when ${approval_type} = 'auto_approved' then 1
          else 0
        end;;
    drill_fields: [contractor_id, status]
  }

  measure: total_advance_amount {
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${advance_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_purchased_amount {
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${purchased_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: average_advance_amount {
    type: average
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${advance_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_projected_revenue_amount {
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${discount_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "The sum of discount amount where status != new, pending or declined."
  }

  measure: total_actual_discount_revenue_amount {
    type: sum
    sql: case
          when ${status} in ('paid') then ${discount_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "The sum of discount amount where status = paid."
  }

  measure: total_purchased_amount_paid {
    type: sum
    sql: case
          when ${status} = 'paid' then ${purchased_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_purchased_amount_active_overdue {
    type: sum
    sql: case
          when ${status} in ('active', 'overdue') then ${purchased_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_purchased_amount_overdue {
    type: sum
    sql: case
          when ${status} in ('overdue') then ${purchased_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_purchased_amount_paid_late {
    type: sum
    sql: case
          when ${status} in ('overdue') then ${purchased_amount}
          when ${status} in ('paid') and ${due_date_raw} < ${settled_at_raw} then ${purchased_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_left_to_repay {
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${purchased_amount} - ${repayment_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_amount_outstanding {
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${advance_amount} - ${repayment_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  # Used to check real amount lost (amount lent - amount repaid)
  # Set overdue more than 6 months to lost
  # Requested by @jaafar.altell@deel.com
  measure: total_amount_outstanding_lost {
    type: sum
    sql: case
          when ${status} in ('lost')
          ---  or (${status} in ('overdue') and current_date() > ${due_date_raw} + interval '6 months') ---Jaafar requested to delete this part
            then ${advance_amount} - ${repayment_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: total_amount_outstanding_overdue {
    type: sum
    sql: case
          when ${status} in ('overdue') then ${advance_amount} - ${repayment_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  # Only overdue if less than 6 months overdue in this view
  measure: total_amount_outstanding_active_overdue {
    type: sum
    sql: case
          when ${status} in ('active')
            or ${status} in ('overdue') ---and current_date() <= ${due_date_raw} + interval '6 months') ---Jaafar requested to delete this part
            then ${advance_amount} - ${repayment_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  # Both lost and overdue so don't need to check due date
  measure: total_amount_outstanding_lost_overdue {
    type: sum
    sql: case
          when ${status} in ('lost', 'overdue') then ${advance_amount} - ${repayment_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: avg_minutes_to_respond {
    type: average
    sql: case
        when ${approved_at_date} is not null or ${declined_at_date} is not null then datediff('minute', ${pending_at_date}, coalesce(${approved_at_date}, ${declined_at_date}))
        else null
        end;;
    value_format: "00.00"
    drill_fields: [contractor_id, status]
    description: "Time in minutes to approve or declined from pending_at."
  }

  measure: avg_days_to_repay_since_approved {
    type: average
    sql: datediff('day', ${approved_at_date}, ${settled_at_date});;
    value_format: "00.00"
    drill_fields: [contractor_id, status]
    description: "Time in days to settle after apporved_at."
  }

  measure: count_new_users {
    type: count_distinct
    sql:  ${contractor_id} ;;
    filters: [is_new_advance_user: "yes"]
    drill_fields: [contractor_id, status]
    description: "The number of users who took their 1st approved advance."
  }

  measure: count_new_paying_users {
    type: count_distinct
    sql:  ${contractor_id} ;;
    filters: [is_new_paying_advance_user: "yes"]
    drill_fields: [contractor_id, status]
    description: "The number of users who paid their 1st advance."
  }

  measure: avg_days_to_repay_since_withdrawn {
    type: average
    sql: ${days_to_repay_against_withdrawn_date} ;;
    value_format: "00.00"
    drill_fields: [contractor_id, status]
    description: "Time in days to settle after withdrawn_at."
  }

  measure: count_external_repayments {
    type: sum
    sql:  ${external_repayments_count} ;;
    drill_fields: [contractor_id, status]
    description: "The number of external repayments user did to repay the advance."
  }

  measure: total_amount_external_repayments {
    type: sum
    sql:  ${external_repayment_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "The amount of external repayments."
  }

  measure: count_internal_repayments {
    type: sum
    sql:  ${internal_repayments_count} ;;
    drill_fields: [contractor_id, status]
    description: "The number of internal repayments user did to repay the advance."
  }

  measure: total_amount_internal_repayments {
    type: sum
    sql:  ${internal_repayment_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "The amount of internal repayments."
  }

  measure: total_amount_repayments {
    type: sum
    sql:  ${repayment_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "The amount of repayments."
  }

  measure: total_advance_limit_amount {
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${limit_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
  }

  measure: pct_out_of_limit_approved {
    type: number
    label: "% of Advance Limit Taken"
    sql: ${total_advance_amount} / nullif(${total_advance_limit_amount}, 0) ;;
    value_format: "0.0%"
    drill_fields: [contractor_id, status]
    description: "The percentage of advance limit taken."
  }

  measure: total_actual_fx_revenue_amount {
    type: sum
    sql: case
          when ${status} in ('paid') then ${fx_revenue_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "Total fx revenue in USD."
  }

  measure: total_actual_revenue_amount {
    type: number
    sql: ${total_actual_discount_revenue_amount} + ${total_actual_fx_revenue_amount};;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "The sum of discount amount and fx revenue."
  }

  measure: total_actual_loss_amount {
    type: sum
    sql:  ${purchased_amount} - ${repayment_amount} ;;
    filters: [days_in_overdue: ">30", status: "overdue"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "The advance amount of overdue advances for more than 30 days minus repayments."
  }

  measure: total_actual_profit_amount {
    type: number
    sql: ${total_actual_revenue_amount} - ${total_actual_loss_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [contractor_id, status]
    description: "Discount amount and fx fees of paid advances excluding advance amount of overdue advances for more than 30 days."
  }


  set: detail {
    fields: [
      advance_id,
      contract_id,
      contractor_id,
      created_at_time,
      pending_at_time,
      updated_at_time,
      agreed_at_time,
      approved_at_time,
      settled_at_time,
      declined_at_time,
      status,
      due_date_time,
      advance_amount,
      discount_amount,
      discount_rate,
      purchased_amount
    ]
  }
}

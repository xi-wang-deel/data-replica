include: "../base/fact_advances.view.lkml"
view: +fact_advances {


##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 03/14/24
## Updated date: 04/03/24
## Description: Table which stores all Deel Advance requests and their current status.

##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }
#}

############
#---SETS---#
############

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: discount_amount_usd_bucket {
    group_label: "4) Buckets and Groups"
    type: string
    sql: case when ${discount_amount_usd} = 0 then '1. 0'
              when ${discount_amount_usd} <= 10 then '2. 0-10'
              when ${discount_amount_usd} > 10 then '3. >10' end;;
    description: "Buckets based on discount advance amount from 0, 0-10, 10+"
  }

  dimension: dynamic_timeframe_created {
    type: string
    sql:
    case
    when {% parameter timeframe_picker %} = 'Date' then ${created_date}
    when {% parameter timeframe_picker %} = 'Week' then ${created_week}
    when {% parameter timeframe_picker %} = 'Month' then ${created_month}
    when {% parameter timeframe_picker %} = 'Quarter' then ${created_quarter}
    end ;;
  }

  dimension: grouped_status {
    group_label: "4) Buckets and Groups"
    type: string
    sql: case
          when ${status} = 'declined' then 'declined'
          when ${status} = 'paid' then 'settled'
          when ${status} = 'new' then 'new'
          else 'approved'
        end;;
  }

  dimension: approved_at_week_str {
    group_label: "1) Advance Details"
    type: string
    sql: ${approved_week} ;;
  }

  dimension: days_in_overdue {
    group_label: "3) Amounts and Counts"
    type: number
    sql: case
          when ${has_been_overdue} = 'Yes' and ${status} = 'overdue' then datediff('day', ${first_overdue_time}, current_date())
          when ${has_been_overdue} = 'Yes' and ${status} = 'paid' then datediff('day', ${first_overdue_time} , ${settled_time})
        end ;;
  }

  dimension_group: return_after_first_approved{
    group_label: "7) Retention Dimensions"
    type: duration
    sql_start: ${dim_advance_user.first_approved_raw} ;;
    sql_end: ${created_raw} ;;
    description: "Calculates the difference beetween first approved created date advance and all following created dates"
  }

  dimension: is_lost_advance {
    group_label: "5) Booleans"
    type: yesno
    sql: ${status} = 'lost' or (${status} = 'overdue' and ${days_in_overdue} >= 17) ;;
    description: "Custom definition agreed w/ Advances team for the los advance: status = lost or in status = overdue for >= 17 days"
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_advance_overdue {
    type: count_distinct
    group_label: "1) General Measures"
    sql:  ${advance_id} ;;
    filters: [status: "overdue", days_in_overdue: "<17"]
    drill_fields: [detail*]
    description: "The number of advances with status = overdue during < 17 days"
  }

  measure: count_advance_lost {
    type: count_distinct
    group_label: "1) General Measures"
    sql:  ${advance_id};;
    drill_fields: [detail*]
    filters: [is_lost_advance: "yes"]
    description: "The number of advances with status = lost or in status = overdue for >= 17 days"
  }

  measure: count_advance_repaid {
    type: count_distinct
    group_label: "1) General Measures"
    sql:  ${advance_id} ;;
    filters: [status: "paid"]
    drill_fields: [detail*]
    description: "The number of advances with status = paid"
  }

  measure: count_advance_paid_late {
    type: count_distinct
    group_label: "3) Repayments Measures"
    sql:  case when ${due_time} < ${settled_time} then ${advance_id} end ;;
    filters: [status: "paid"]
    drill_fields: [detail*]
    description: "The number of advances with status = paid and settled after due date"
  }

  measure: count_advance_is_within_grace_period {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ${is_within_grace_period} then 1
          else 0
        end;;
    drill_fields: [detail*]
    description: "The number of advances settled within the grace period"
  }

  measure: count_advance_not_repaid_outside_grace_period {
    type: count_distinct
    group_label: "3) Repayments Measures"
    sql: case
          when ${status} not in ('paid','declined','new') then ${advance_id}
        end;;
    filters: [is_within_grace_period: "no"]
    drill_fields: [detail*]
    description: "The number of advances settled outside of the grace period"
  }

  measure: total_revenue_paid {
    type: sum
    group_label: "2) Revenue Measures"
    sql:  ${discount_amount_usd} ;;
    filters: [status: "paid"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
    description: "Total settled discount amount"
  }

  measure: total_amount_is_within_grace_period {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ${is_within_grace_period} then ${advance_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
    description: "Total settled advance amount within grace period"
  }

  measure: total_amount_not_repaid_outside_grace_period {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ${status} not in ('paid','declined','new') then ${advance_amount_usd}
        end;;
    filters: [is_within_grace_period: "no"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
    description: "Total settled advance amount outside of grace period"
  }

  measure: total_advance_amount_requested_usd {
    type: sum
    group_label: "1) General Measures"
    sql: ${advance_amount_usd} ;;
    filters: [status: "-new, -declined"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
    description: "Total advance amount requested in USD"
  }

  measure: total_advance_amount_usd_requested {
    type: sum
    group_label: "1) General Measures"
    sql: ${advance_amount_usd} ;;
    filters: [status: "-new, -declined"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
    description: "Total advance amount requested"
  }

  measure: total_advance_amount_requested_w_declined_usd {
    type: sum
    group_label: "1) General Measures"
    sql: ${advance_amount_usd} ;;
    filters: [status: "-new"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
    description: "Total advance amount requested including declined for business control in USD"
  }

  measure: approved_count {
    type: count_distinct
    group_label: "1) General Measures"
    sql: ${advance_id};;
    drill_fields: [detail*]
    filters: [status: "-new, -declined"]
    description: "Total number of advances approved"
  }

  measure: avg_amount {
    group_label: "1) General Measures"
    type: average
    value_format_name: decimal_2
    filters: [status: "-new, -declined"]
    sql: ${advance_amount_usd};;
    drill_fields: [detail*]
    description: "Avg advance amount"
  }

  measure: total_exchange_amount {
    type: sum
    group_label: "4) FX Advances Measures"
    value_format_name: decimal_1
    filters: [status: "-new, -declined"]
    sql: ${exchange_amount};;
    drill_fields: [detail*]
    description: "Total advance exchange amount"
  }

  measure: distinct_users {
    type: count_distinct
    group_label: "1) General Measures"
    sql: ${contractor_id};;
    drill_fields: [detail*]
    description: "The number of unique contractors"
  }

  measure: total_advance_amount_usd {
    type: sum
    group_label: "1) General Measures"
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${advance_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "Total advance amount with status (excluding discount amount) = new, pending, declined"
  }

  measure: total_purchased_amount_usd {
    group_label: "1) General Measures"
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${purchased_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "Total purchased advance amount (including discount amount) with status = new, pending, declined"
  }

  measure: average_advance_amount_usd {
    group_label: "1) General Measures"
    type: average
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${advance_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "Avg advance amoun with status = new, pending, declined"
  }

  measure: total_projected_revenue_amount {
    group_label: "2) Revenue Measures"
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${discount_amount_usd} + ifnull(${fx_revenue_usd},0)
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "Amount of projected revenue (discount amount + fx revenue)"
  }

  measure: total_actual_discount_revenue_amount {
    group_label: "2) Revenue Measures"
    type: sum
    sql: case
          when ${repayment_amount_usd} - ${advance_amount_usd} > 0 then ${repayment_amount_usd} - ${advance_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of repaid discount amount"
  }

  measure: total_purchased_amount_paid_usd {
    group_label: "1) General Measures"
    type: sum
    sql: case
          when ${status} = 'paid' then ${purchased_amount_usd}
          else coalesce(${repayment_amount_usd}, 0)
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of repaid purchased amount"
  }

  measure: total_purchased_amount_active_usd {
    group_label: "1) General Measures"
    type: sum
    sql: case
          when ${status} in ('active') then ${purchased_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of purchased amount where status = active"
  }

  measure: total_purchased_amount_overdue_usd {
    group_label: "1) General Measures"
    type: sum
    sql: case
          when ${status} in ('overdue') then ${purchased_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of purchased amount where status = overdue minus repaid amount"
  }

  measure: total_purchased_amount_paid_late_usd {
    group_label: "1) General Measures"
    type: sum
    sql: case
          when ${status} in ('overdue') then ${purchased_amount_usd}
          when ${status} in ('paid') and ${due_raw} < ${settled_raw} then ${purchased_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of purchased amount where status = overdue or paid after due date"
  }

  measure: total_left_to_repay {
    group_label: "3) Repayments Measures"
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${purchased_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of amounts left to repay = purchased amount - repayment amount"
  }

  measure: total_amount_outstanding {
    group_label: "3) Repayments Measures"
    type: sum
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${advance_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of amounts left to repay w/o discount amounts = advance amount - repayment amount"
  }

  # Used to check real amount lost (amount lent - amount repaid)
  # Set overdue more than 6 months to lost
  # Requested by @jaafar.altell@deel.com
  measure: total_amount_outstanding_lost {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ${status} in ('lost') or (${status} = 'overdue' and ${days_in_overdue} >= 17)
            then ${advance_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of advance amounts w/o discount amounts and repayments with status = lost"
  }

  measure: total_amount_outstanding_overdue {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ${status} in ('overdue') then ${advance_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of advance amounts w/o discount amounts and repayments with status = overdue"
  }

  # Only overdue if less than 6 months overdue in this view
  measure: total_amount_outstanding_active_overdue {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ${status} in ('active')
            or ${status} in ('overdue')
            then ${advance_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of advance amounts w/o discount amounts and repayments with status = active or overdue"
  }

  # Both lost and overdue so don't need to check due date
  measure: total_amount_outstanding_lost_overdue {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ${status} in ('lost', 'overdue') then ${advance_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of advance amounts w/o discount amounts and repayments with status = lost or overdue"
  }

  # Defaulted defined as lost or overdue == due_date < current_date - 180 days (6 months)
  measure: total_amount_defaulted {
    type: sum
    group_label: "3) Repayments Measures"
    sql: case
          when ((${status} = 'lost') or ( ${status} = 'overdue' and ${due_date} < DATEADD(day, -180, current_date)))
          then ${advance_amount_usd} - ${repayment_amount_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of advance amounts w/o discount amounts and repayments with status = lost or (status = overdue AND due_date < current_date - 180 days (6 months))"
  }

  measure: count_new_users {
    type: count_distinct
    group_label: "1) General Measures"
    sql:  ${contractor_id} ;;
    filters: [is_new_advance_user: "yes"]
    drill_fields: [detail*]
    description: "The number of users who took their 1st approved advance"
  }

  measure: count_new_paying_users {
    type: count_distinct
    group_label: "1) General Measures"
    sql:  ${contractor_id} ;;
    filters: [is_new_paying_advance_user: "yes"]
    drill_fields: [detail*]
    description: "The number of users who took not fee-free advance the 1st time"
  }

  measure: avg_days_to_repay_since_withdrawn {
    hidden: yes
    type: average
    group_label: "3) Repayments Measures"
    sql: ${days_to_repay_against_withdrawn_date} ;;
    value_format: "00.00"
    drill_fields: [detail*]
    description: "Time in days to settle after withdrawn_at"
  }

  measure: count_external_repayments {
    type: sum
    group_label: "3) Repayments Measures"
    sql:  ${external_repayments_count} ;;
    drill_fields: [detail*]
    description: "The number of external repayments user did to repay the advance"
  }

  measure: total_amount_external_repayments {
    type: sum
    group_label: "3) Repayments Measures"
    sql:  ${external_repayment_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The amount of external repayments"
  }

  measure: count_internal_repayments {
    type: sum
    group_label: "3) Repayments Measures"
    sql:  ${internal_repayments_count} ;;
    drill_fields: [detail*]
    description: "The number of internal repayments user did to repay the advance"
  }

  measure: total_amount_internal_repayments {
    type: sum
    group_label: "3) Repayments Measures"
    sql:  ${internal_repayment_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The amount of internal repayments"
  }

  measure: total_amount_repayments {
    type: sum
    group_label: "3) Repayments Measures"
    sql:  ${repayment_amount_usd} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The amount of repayments"
  }

  measure: total_advance_limit_amount {
    type: sum
    group_label: "1) General Measures"
    sql: case
          when ${status} not in ('new', 'pending', 'declined') then ${limit_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of advance limits"
  }

  measure: pct_out_of_limit_approved {
    type: number
    group_label: "1) General Measures"
    label: "% of Advance Limit Taken"
    sql: ${total_advance_amount_usd} / nullif(${total_advance_limit_amount}, 0) ;;
    value_format: "0.0%"
    drill_fields: [detail*]
    description: "The percentage of advance limit taken"
  }

  measure: total_actual_fx_revenue_amount {
    type: sum
    group_label: "2) Revenue Measures"
    sql: case
          when ${status} in ('paid') then ${fx_revenue_usd}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "Total fx revenue in USD"
  }

  measure: total_actual_revenue_amount {
    type: number
    group_label: "2) Revenue Measures"
    sql: ${total_actual_discount_revenue_amount} + ${total_actual_fx_revenue_amount};;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The sum of discount amount and fx revenue"
  }

  measure: total_actual_loss_amount {
    type: sum
    group_label: "2) Revenue Measures"
    sql:  ${purchased_amount_usd} - ${repayment_amount_usd} ;;
    filters: [days_in_overdue: ">30", status: "overdue"]
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "The advance amount of overdue advances for more than 30 days minus repayments"
  }

  measure: total_actual_profit_amount {
    type: number
    group_label: "2) Revenue Measures"
    sql: ${total_actual_revenue_amount} - ${total_actual_loss_amount} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    drill_fields: [detail*]
    description: "Discount amount and fx fees of paid advances excluding advance amount of overdue advances for more than 30 days"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

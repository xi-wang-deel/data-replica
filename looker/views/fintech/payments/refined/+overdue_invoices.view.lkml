include: "../base/overdue_invoices.view.lkml"

view: +overdue_invoices {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 12/13/24
## Updated date: 12/13/24
## Description: This invoicing model is focused on overdue invoices history. Each line in the table represents information relevant to 1 child invoice on a specific date.


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "A parameter used to change the date aggregation"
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

  dimension: days_after_issued_date_cnt {
    group_label: "1) Invoice Details"
    type: number
    sql: datediff(day, ${issued_date}, ${reporting_date}});;
    description: "The number of days after issued date (in some cases issued date might be after due date)."
  }

  dimension: collection_stages {
    group_label: "6) Process Details"
    type: string
    sql: case
            when ${days_overdue} <= 7 then '0. [0-7] CSM Email'
            when ${days_overdue} <= 10 then '1. [8-10] CSM Calls'
            when ${days_overdue} <= 19 then '2. [11-19] CSM Manager'
            when ${days_overdue} > 19 then '3. [20+] Credit Control'
        end;;
    description: "Collection process is divided into steps and the onboarding step, in each step we escalate the collection step until the point we can stop giving service to the customer."
  }

  dimension: collection_actions {
    group_label: "6) Process Details"
    type: string
    sql: case
            when ${days_overdue} < 5 then '0. No Action'
            when
                ${days_overdue} <= 8
                then '1. CS Team: The responsible CSM will reach out to the customer in the normal communication method they use'
            when ${days_overdue} <= 11 then '2. CS Team: The responsible CSM team will call the customer offices to ensure the payment will happen.'
            when
                ${days_overdue} <= 19
                then
                    '3. CS Team & CC Team: The responsible CSM team will call the customer offices to ensure the payment will happen. '
                    || 'Credit control team will call the customer again to make sure the message was delivered.'
            when ${days_overdue} <= 24 then '4. CC Team: Demand Letter'
            when ${days_overdue} <= 28 then '5. Legal Team: Call the Customer'
            when ${days_overdue} > 28 then '6. Legal Team: Post Legal Letter'
        end;;
    description: "The list of actions team should perform based on overdue days."
  }

  dimension: overdue_days_bucket {
    group_label: "6) Process Details"
    type: string
    sql: case
            when ${days_overdue} = 0 then '2. On due date'
            when ${days_overdue} <= 10 then '3. 1-10'
            when ${days_overdue} <= 20 then '4. 11-20'
            when ${days_overdue} <= 30 then '5. 21-30'
            when ${days_overdue} <= 60 then '6. 31-60'
            when ${days_overdue} <= 90 then '7. 61-90'
            when ${days_overdue} <= 120 then '8. 91-120'
            when ${days_overdue} > 120 then '9. 121+'
        end;;
    description: "Buckets based on day diff between paid date/current date and due date."
  }

  dimension: is_month_last_day_or_now {
    group_label: "4) Booleans"
    type: yesno
    sql: extract(day from dateadd(day, 1, ${reporting_date})) = 1 or ${reporting_date} = current_date;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: is_month_24th_day {
    group_label: "4) Booleans"
    type: yesno
    sql: extract(day from ${reporting_date}::date) = 24;;
    description: "Indicates if it's the 24th of the month —> day before Deel runs EOR payroll."
  }

  dimension_group: paid_or_current {
    group_label: "5) Dates and Timestamps"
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
    sql: coalesce(
            iff(
                ${payment_method_type} = 'push',
                ${money_received_raw}, coalesce(${paid_raw}, ${money_received_raw})
            ), current_date) ;;
    description: "For currently paid invoices shows paid date, for currently overdue — current date."
  }

  dimension: current_overdue_days_cnt {
    group_label: "1) Invoice Details"
    type: number
    sql: datediff(day, ${due_date}, ${paid_or_current_date}});;
    description: "The current number of days in overdue status."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: total_amount_overdue_usd {
    group_label: "1) Total Amounts"
    type: sum
    sql: ${amount_usd} ;;
    value_format_name: usd
    description: "The sum of amount USD."
    drill_fields: [detail*]
  }

  measure: total_amount_overdue_now_usd {
    group_label: "1) Total Amounts"
    type: sum
    sql: ${amount_usd} ;;
    value_format_name: usd
    filters: [is_overdue_now: "yes"]
    description: "The sum of amount USD overdue now."
    drill_fields: [detail*]
  }

  measure: count_overdue_invoices {
    group_label: "2) Total Counts"
    type: count_distinct
    sql: ${invoice_id} ;;
    description: "The number of overdue invoices"
    drill_fields: [detail*]
  }

  measure: count_overdue_now_invoices {
    group_label: "2) Total Counts"
    type: count_distinct
    sql: ${invoice_id} ;;
    description: "The number of overdue now invoices"
    drill_fields: [detail*]
  }

  measure: count_organizations {
    group_label: "2) Total Counts"
    type: count_distinct
    sql: ${organization_id} ;;
    description: "The number of organizations with overdue invoices."
    drill_fields: [detail*]
  }

  measure: total_amount_overdue_more_30d_usd {
    group_label: "1) Total Amounts"
    type: sum
    filters: [days_overdue: ">30"]
    sql: ${amount_usd} ;;
    value_format_name: usd
    description: "The sum of amount USD for more than 30 days."
    drill_fields: [detail*]
  }

  measure: count_overdue_invoices_more_30d {
    group_label: "2) Total Counts"
    type: count_distinct
    filters: [days_overdue: ">30"]
    sql: ${invoice_id} ;;
    description: "The number of overdue invoices for more than 30 days."
    drill_fields: [detail*]
  }

  measure: max_overdue_days_cnt {
    group_label: "3) Max Measures"
    type: max
    sql: ${days_overdue} ;;
    description: "The maximum number of days invoice is overdue."
    drill_fields: [detail*]
  }

  measure: avg_overdue_days_cnt {
    group_label: "4) Avg Measures"
    type: average
    value_format_name: decimal_1
    sql: ${days_overdue} ;;
    description: "The average number of days invoice is overdue."
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{


#}

}

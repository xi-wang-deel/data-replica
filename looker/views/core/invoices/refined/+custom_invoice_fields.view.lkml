include: "/looker/views/core/invoices/base/_custom_invoice_fields_interface.view.lkml"

view: custom_invoice_fields {
  extends: [_custom_invoice_fields_interface]

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:04/21/25;;
## Updated date:04/21/25;;
## Description:'';;

#}

##################
  #---PARAMETERS---#
  ##################

  parameter: date_granularity_param {
    type: unquoted
    allowed_value: {value: "Daily"}
    allowed_value: {value: "Weekly"}
    allowed_value: {value: "Monthly"}
    allowed_value: {value: "Quarterly"}
  }

##################
#---DIMENSIONS---#
##################

#{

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

  dimension: created_date_category {
    description: "Category of the created timestamp. '30 days +' if created more than 30 days ago"
    type: string
    sql: case
          when datediff('day', ${created_date}, current_date()) > 30 then ' 30 days +'
          else to_char(${created_date}, 'yyyy-mm-dd')
      end ;;
  }

  dimension: created_dynamic_timeframe {
    group_label: "Dynamic Dimensions"
    label: "Created Date Breakdown"
    sql:
    {% if date_granularity_param._parameter_value == 'Daily' %}
      ${created_date}}
    {% elsif date_granularity_param._parameter_value == 'Weekly' %}
      ${created_week}
    {% elsif date_granularity_param._parameter_value == 'Monthly' %}
      ${created_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${created_quarter}
    {% else %}
      ${created_date}
    {% endif %} ;;
    description: "Dynamic timeframe allowing date agregation - created."
  }

  dimension: paid_dynamic_timeframe {
    group_label: "Dynamic Dimensions"
    label: "Paid Date Breakdown"
    sql:
    {% if date_granularity_param._parameter_value == 'Daily' %}
      ${paid_date}
    {% elsif date_granularity_param._parameter_value == 'Weekly' %}
      ${paid_week}
    {% elsif date_granularity_param._parameter_value == 'Monthly' %}
      ${paid_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${paid_quarter}
    {% else %}
      ${paid_date}
    {% endif %} ;;
    description: "Dynamic timeframe allowing date agregation - paid."
  }

  dimension: processed_dynamic_timeframe {
    group_label: "Dynamic Dimensions"
    label: "Processed Date Breakdown"
    sql:
    {% if date_granularity_param._parameter_value == 'Daily' %}
      ${processed_date}
    {% elsif date_granularity_param._parameter_value == 'Weekly' %}
      ${processed_week}
    {% elsif date_granularity_param._parameter_value == 'Monthly' %}
      ${processed_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${processed_quarter}
    {% else %}
      ${processed_date}
    {% endif %} ;;
    description: "Dynamic timeframe allowing date agregation - processed."
  }

  dimension: payment_processed_dynamic_timeframe {
    group_label: "Dynamic Dimensions"
    label: "Payment Processed Date Breakdown"
    sql:
    {% if date_granularity_param._parameter_value == 'Daily' %}
      ${payment_processed_date}
    {% elsif date_granularity_param._parameter_value == 'Weekly' %}
      ${payment_processed_week}
    {% elsif date_granularity_param._parameter_value == 'Monthly' %}
      ${payment_processed_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${payment_processed_quarter}
    {% else %}
      ${payment_processed_date}
    {% endif %} ;;
    description: "Dynamic timeframe allowing date agregation - payment_processed."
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

  dimension: is_net_payment_terms {
      type: yesno
      sql: ${organization_payment_terms_id} is not null ;;
      description: "True if it has Net payment terms (has organization payment terms ID on the invoice)."
  }

  dimension: is_updated_after_25th {
    description: "If the invoice is updated after the 25th day of the month"
    type: yesno
    sql: date_part(day,${updated_raw}) >= 25 ;;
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
    sql: ifnull(${fee}/${conversion_rate},0) ;;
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

  dimension: paid_or_current_date {
      group_label: "» Credit Control"
      type: date
      hidden: yes
      sql: coalesce(case when ${payment_method_type} = 'pull' then ${paid_date}
                when ${payment_method_type} = 'push' then ${money_received_date} end, coalesce( ${money_received_date}, current_date()));;
  }

  dimension: is_automated {
    group_label: "»Parent invoice dimensions"
    type: yesno
    sql: case when (${automation_rule_id} > 0 or ${automation_rule_id} = -202) then true else false end ;;
    description: "Automation_rule_id > 0 or -202"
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
    sql: case when ${days_past_due_date} < 0 then '1.  Before due date'
            when ${days_past_due_date} = 0 then '2.  On due date'
            when ${days_past_due_date} <= 10 then '3.  1-10'
            when ${days_past_due_date} <= 20 then '4.  11-20'
            when ${days_past_due_date} <= 30 then '5.  21-30'
            when ${days_past_due_date} <= 60 then '6.  31-60'
            when ${days_past_due_date} <= 90 then '7.  61-90'
            when ${days_past_due_date} <= 120 then '8.  91-120'
            when ${days_past_due_date} > 120 then '9.  121+' end;;
    description: "Buckets based on day diff between paid date/current date and due date."
  }

  dimension: early_payout_fee {
    type: number
    group_label: "Early Payout"
    sql: abs(${TABLE}."EARLY_PAYOUT_FEE") ;;
    description: "Early Payout Fee"
  }

  dimension: is_netx_paid_late {
    type:  yesno
    sql: case when ${money_received_time} is not null then (${due_date} < ${money_received_time}) end ;;
    description: "True if it was paid even accounting for Net payment terms. Only use with Net payment terms invoices."
  }

  dimension: is_pro_rata {
    description: "If a pro rata type invoice line item is present"
    type: yesno
    sql: iff(${TABLE}."PRO_RATA" is not null, true, false);;
  }

  dimension_group: between_created_and_processed {
    group_label: "Processing Times"
    type: duration
    intervals: [minute, hour, day, week, month, year]
    sql_start: ${created_raw} ;;
    sql_end: ${processed_raw} ;;
  }

  dimension: is_currently_overdue {
    group_label: "» Credit Control"
    type: yesno
    sql: iff(${due_date} < current_date() and ${status} in ('pending', 'processing'), true, false);;
    description: "Checks if due date is before overdue limit (current date - 15 days). For Non-NetX works on the child invoice level, for NetX on the parent invoice level"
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

#}

#################
#--- MEASURES ---#
#################

#{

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
    description: "Distinct count of profile_id"
    type: count_distinct
    sql: ${profile_id};;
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

  dimension: is_adjusted {
    description: "yes if the adjustment amount is not equal to zero"
    type: yesno
    sql: case when ${adjustment} <> 0.00 then true end ;;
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

  measure: p95_time_to_processed_hours {
  type: percentile
  percentile: 95
  sql: ${hours_between_created_and_processed} ;;
  value_format: "0.0"
  description: "P90 Time to Process (hrs) - time between created and Processed"
}

  measure: first_money_received_date {
    type: date
    description: "The first money received date. For the query subset records, it will take the first money received date of the records"
    sql: min(${money_received_date}) ;;
  }

#}

  }

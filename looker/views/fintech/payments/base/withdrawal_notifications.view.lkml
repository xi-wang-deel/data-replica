view: withdrawal_notifications {
    sql_table_name:
        -- if dev -- dev_analytics.payments.withdrawal_notifications
        -- if prod -- analytics.payments.withdrawal_notifications
    ;;

  dimension_group: completed {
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
    sql: CAST(${TABLE}."COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: external_ref {
    type: string
    sql: ${TABLE}."EXTERNAL_REF" ;;
  }

  dimension: notes {
    type: string
    sql: ${TABLE}."NOTES" ;;
  }

  dimension: notification_type {
    type: string
    sql: ${TABLE}."NOTIFICATION_TYPE" ;;
  }

  dimension: ops_review_status {
    type: string
    sql: ${TABLE}."OPS_REVIEW_STATUS" ;;
  }

  dimension: payment_id {
    type: number
    sql: ${TABLE}."PAYMENT_ID" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: provider_delay_duration {
    type: string
    sql: ${TABLE}."PROVIDER_DELAY_DURATION" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: withdrawal_notification_id {
    type: number
    sql: ${TABLE}."WITHDRAWAL_NOTIFICATION_ID" ;;
    primary_key: yes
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

  dimension: dynamic_timeframe_completed {
    type: string
    sql:
    CASE
    WHEN ${ops_review_status} = 'COMPLETED' and {% parameter timeframe_picker %} = 'Date' THEN ${updated_date}
    WHEN ${ops_review_status} = 'COMPLETED' and {% parameter timeframe_picker %} = 'Week' THEN ${updated_week}
    WHEN ${ops_review_status} = 'COMPLETED' and {% parameter timeframe_picker %} = 'Month' THEN ${updated_month}
    WHEN ${ops_review_status} = 'COMPLETED' and {% parameter timeframe_picker %} = 'Quarter' THEN ${updated_quarter}
    END ;;
  }

  dimension: time_to_completed_hours {
    type:  number
    sql: case
            when ${ops_review_status} = 'COMPLETED' then datediff(minutes, ${created_time}, ${updated_time}) / 60
            else null
         end ;;
  }

  dimension: rfi_type {
    type: string
    sql: ${TABLE}."RFI_TYPE" ;;
  }

  dimension: is_known_error {
    type: yesno
    sql: ${TABLE}."IS_KNOWN_ERROR" ;;
  }

  dimension: is_linked_to_payment {
    type: yesno
    sql: ${TABLE}."IS_LINKED_TO_PAYMENT" ;;
  }

  dimension_group: linked_payment_created {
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
    sql: CAST(${TABLE}."LINKED_PAYMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: moved_to_in_progress {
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
    sql: CAST(${TABLE}."MOVED_TO_IN_PROGRESS_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: moved_to_completed {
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
    sql: CAST(${TABLE}."MOVED_TO_COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: linked_to_withdrawal {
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
    sql: CAST(${TABLE}."LINKED_TO_WITHDRAWAL_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_response_time {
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
    sql: CAST(${TABLE}."FIRST_RESPONSE_TIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_completion_time {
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
    sql: CAST(${TABLE}."FIRST_COMPLETION_TIME" AS TIMESTAMP_NTZ) ;;
  }

########################
#---CUSTOM DIMENSION---#
########################

##'UPDATE' to be changed to 'FAILURE'
  dimension_group: withdrawal_notification_ended_at {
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
    sql: iff(${notification_type} = 'FAILURE' and ${is_known_error} = 'FALSE',  coalesce(${first_response_time_raw}, ${first_completion_time_raw}, current_timestamp()), null) ;;
  }

  dimension_group: rfi_ended_at {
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
    sql: iff(${notification_type} = 'RFI',  coalesce(${first_response_time_raw}, ${first_completion_time_raw}, current_timestamp()), null) ;;
  }

  dimension_group: withdrawal_notification_time_elapsed {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_raw} ;;
    sql_end: ${withdrawal_notification_ended_at_raw};;
    description: "Time since withdrawal notification was created and completed"
  }

  dimension_group: rfi_time_elapsed {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_raw} ;;
    sql_end: ${rfi_ended_at_raw};;
    description: "Time since RFI was created and completed"
  }



############
#---SETS---#
############

  set: detail {
    fields: [
      created_time,
      completed_time,
      payment_id,
      provider,
      notification_type,
      time_to_completed_hours
    ]
  }

  #######################
  # MEASURES
  #######################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_not_linked_with_payment {
    type: sum
    sql: case when ${payment_id} is null then 1 end;;
    drill_fields: [detail*]
  }

  measure: count_linked_with_payment {
    type: sum
    sql: case when ${payment_id} is not null then 1 end;;
    drill_fields: [detail*]
  }

  measure: count_completed {
    hidden: yes
    type: sum
    sql: case when ${ops_review_status} = 'COMPLETED' then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: count_known_errors {
    type: sum
    sql: case when ${is_known_error} and ${notification_type} = 'FAILURE' then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: count_rfi_automated {
    type: sum
    sql: case when ${is_known_error} and ${notification_type} = 'RFI' then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: count_payments_delayed {
    type: count_distinct
    sql: case when  ${notification_type} = 'PROVIDER_DELAY' then ${payment_id} end ;;
    drill_fields: [detail*]
  }

  measure: count_eta_updates_notifications {
    type: count_distinct
    sql: case when  ${notification_type} = 'ETA_UPDATE' then ${withdrawal_notification_id} end ;;
    drill_fields: [detail*]
  }

  measure: count_payments_with_eta_updates_notifications {
    type: count_distinct
    sql: case when  ${notification_type} = 'ETA_UPDATE' then ${payment_id} end ;;
    drill_fields: [detail*]
  }

  measure: pct_completed {
    type: number
    sql: ${count_completed} / nullif(${count}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

  measure: count_rfi_notifications {
    type: sum
    sql:  case when ${notification_type} = 'RFI' then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: count_completed_rfis {
    hidden: yes
    type: sum
    sql:  case when ${notification_type} = 'RFI' and ${ops_review_status} = 'COMPLETED' then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: count_withdrawal_notifications_24hs_sla_breached {
    type: sum
    group_label: "Processing times"
    sql:  case when ${minutes_withdrawal_notification_time_elapsed} >1440 then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: count_rfi_24hs_sla_breached {
    type: sum
    group_label: "Processing times"
    sql:  case when ${minutes_rfi_time_elapsed} >1440 then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: count_withdrawal_notifications_updates {
    type: sum
    group_label: "Processing times"
    sql: case when ${is_known_error} = 'FALSE' and ${notification_type} = 'FAILURE' then 1 else 0 end ;; ###to be changed to Failure
    drill_fields: [detail*]
  }

  measure: avg_time_to_completed_hours {
    type: average
    sql:  ${time_to_completed_hours} ;;
    drill_fields: [detail*]
  }

  measure: days_payment_created_to_notification_created {
    type:  average
    group_label: "Processing times"
    sql: timestampdiff(hour, ${linked_payment_created_raw}, ${created_raw}) / 24 ;;
  }

  measure: days_notification_created_to_linked_to_payment {
    type:  average
    group_label: "Processing times"
    sql: timestampdiff(hour, ${created_raw}, ${linked_to_withdrawal_raw}) / 24 ;;
  }

  measure: days_linked_to_payment_to_completed {
    type:  average
    group_label: "Processing times"
    sql: timestampdiff(hour, ${linked_to_withdrawal_raw}, ${moved_to_completed_raw}) / 24 ;;
  }

  measure: days_payment_created_to_completed {
    type:  average
    group_label: "Processing times"
    sql: timestampdiff(hour, ${created_raw}, ${moved_to_completed_raw}) / 24 ;;
  }

  measure: pct_not_linked_with_payment {
    type: number
    sql: ${count_not_linked_with_payment} / nullif(${count}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

  measure: pct_withdrawal_notification_24hs_sla_breached {
    type: number
    group_label: "Processing times"
    label: "% Withdrawal notification SLA breached(24hs)"
    sql: ${count_withdrawal_notifications_24hs_sla_breached} / nullif(${count_withdrawal_notifications_updates}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

  measure: pct_rfi_24hs_sla_breached {
    type: number
    group_label: "Processing times"
    label: "% RFI SLA breached(24hs)"
    sql: ${count_rfi_24hs_sla_breached} / nullif(${count_rfi_notifications}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

}

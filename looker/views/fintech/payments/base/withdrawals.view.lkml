view: withdrawals {
  sql_table_name:
    -- if dev -- dev_analytics.payments.withdrawals
    -- if prod -- analytics.payments.withdrawals
    ;;

  dimension: approval_required_reason {
    type: string
    sql: ${TABLE}."APPROVAL_REQUIRED_REASON" ;;
  }

  dimension: automation_rule_id {
    type: number
    sql: ${TABLE}."AUTOMATION_RULE_ID" ;;
  }

  dimension: client_method {
    type: number
    sql: ${TABLE}."CLIENT_METHOD" ;;
  }

  dimension: country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: payments_method_uuid {
    type: string
    sql: ${TABLE}."PAYMENTS_METHOD_UUID" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: external_transaction_id {
    type: string
    sql: ${TABLE}."EXTERNAL_TRANSACTION_ID" ;;
  }

  dimension: withdrawer_profile_id {
    type: string
    sql: ${TABLE}."WITHDRAWER_PROFILE_ID" ;;
  }

  dimension: last_payin_organization_id {
    type: string
    description: "Organization ID of the last organization who did a payment to the contractor previous to the withdrawal. This is the org who paid the latest child invoice of PAYMENT type to that contractor profile id before the withdrawal was created"
    sql: ${TABLE}."LAST_PAYIN_ORGANIZATION_ID" ;;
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
    sql: CAST(${TABLE}."PAID_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }

  dimension: payment_method_group {
    type: string
    sql:
      case
        when ${TABLE}."PAYMENT_METHOD" in ('coinbase')
          then 'crypto'
        else 'non-crypto'
      end;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: type_group {
    type: string
    sql: case
          when ${TABLE}."TYPE" = 'swift_code' then 'swift_code'
          when ${TABLE}."TYPE" is not null and ${TABLE}."TYPE" != 'swift_code' then 'other'
        end ;;
  }

  dimension: payment_provider {
    type: string
    sql: ${TABLE}."PAYMENT_PROVIDER" ;;
    drill_fields: [currency]
  }

  dimension: purpose {
    type: string
    sql: ${TABLE}."PURPOSE" ;;
  }

  dimension: reference {
    type: string
    sql: ${TABLE}."REFERENCE" ;;
  }

  dimension: revenue {
    type: number
    sql: ${TABLE}."REVENUE" ;;
  }

  dimension: settlement_amount {
    type: number
    sql: ${TABLE}."SETTLEMENT_AMOUNT" ;;
  }

  dimension: settlement_currency {
    type: string
    sql: ${TABLE}."SETTLEMENT_CURRENCY" ;;
  }

  dimension: transaction_currency {
    type: string
    sql: ${TABLE}."TRANSACTION_CURRENCY" ;;
  }

  dimension: transaction_currency_with_crypto {
    type: string
    sql: ${TABLE}."TRANSACTION_CURRENCY_WITH_CRYPTO" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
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

  dimension: used_psp {
    type: string
    sql: ${TABLE}."USED_PSP" ;;
  }

  dimension: withdrawal_id {
    type: number
    sql: ${TABLE}."WITHDRAWAL_ID" ;;
    primary_key: yes
  }

  dimension: withdrawal_method {
    type: number
    sql: ${TABLE}."WITHDRAWAL_METHOD" ;;
  }

  dimension: withdrawal_amount_usd {
    type: number
    sql: ${TABLE}."WITHDRAWAL_AMOUNT_USD" ;;
  }

  dimension: created_date_category {
    type: string
    sql: case
          when datediff('day',${TABLE}."CREATED_AT",current_date()) > 30 then ' 30 days +'
          else to_char(${TABLE}."CREATED_AT",'yyyy-mm-dd')
        end ;;
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
  }

  dimension: skip_fees {
    type: yesno
    sql: ${TABLE}."SKIP_FEES" ;;
  }

  dimension: is_net_new_per_withdrawer_profile_id_payment_provider {
    type: yesno
    description: "Whether or not the withdrawal is net new (first paid withdrawal), when partitioned by withdrawer profile id and payment provider"
    sql: ${TABLE}."IS_NET_NEW_PER_WITHDRAWER_PROFILE_ID_PAYMENT_PROVIDER" ;;
  }

  dimension: is_net_new_per_withdrawer_profile_id_payment_provider_currency {
    type: yesno
    description: "Whether or not the withdrawal is net new (first paid withdrawal), when partitioned by withdrawer profile id, payment provider, and currency"
    sql: ${TABLE}."IS_NET_NEW_PER_WITHDRAWER_PROFILE_ID_PAYMENT_PROVIDER_CURRENCY" ;;
  }

  dimension: custom_payment_method {
    type: string
    sql: ${TABLE}."CUSTOM_PAYMENT_METHOD";;
    description: "Granular custom payment method grouping field requested in DR-8254"
  }

  dimension: ict_card_brand {
    label: "ICT Card Brand"
    type: string
    sql: ${TABLE}."ICT_CARD_BRAND";;
    description: "Brand of card used for instant_card_transfer (ict) payment method: VISA, MC (i.e. Mastercard), null"
  }

  dimension: is_delayed {
    type: yesno
    description: "Yes if there's at least one PROVIDER_DELAY notification, No otherwise "
    sql: ${TABLE}."IS_DELAYED" ;;
  }

  dimension: payout_method {
    type: string
    sql:  CASE
      WHEN ${payment_method} in ('bvnk', 'coinbase') THEN 'payout_crypto'
      WHEN ${payment_method} in ('pay_pal',
              'revolut',
              'transferwise',
              'payoneer',
              'deel_card',
              'instant_card_transfer',
              'pix',
              'astropay',
              'dolarapp',
              'alviere')
            THEN 'payouts_wallet'
      ELSE 'payouts_bank_transfer'
      END ;;
    description: "Type of payout method"
  }

  dimension_group: first_ever_failed_cancelled_at {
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
    sql: CAST(${TABLE}."FIRST_EVER_FAILED_CANCELLED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_ever_paid_at {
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
    sql: CAST(${TABLE}."FIRST_EVER_PAID_AT" AS TIMESTAMP_NTZ) ;;
  }

  ##################
  #---PARAMETERS---#
  ##################

  parameter: timeframe_end_date {
    type: date_time
    default_value: "1990-01-01"
    description: "Timeframe end date."
  }

  parameter: date_granularity_param {
    type: unquoted
    allowed_value: {value: "Daily"}
    allowed_value: {value: "Weekly"}
    allowed_value: {value: "Monthly"}
    allowed_value: {value: "Quarterly"}
  }

    ##############################
    #-- Dynamic Behavior --#
    ##############################

  dimension: date_granularity_dynamic {
    group_label: "Dynamic Dimensions"
    label: "Withdrawals Created Date"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    sql:
    {% if date_granularity_param._parameter_value == 'Daily' %}
      ${created_date}
    {% elsif date_granularity_param._parameter_value == 'Weekly' %}
      ${created_week}
    {% elsif date_granularity_param._parameter_value == 'Monthly' %}
      ${created_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${created_quarter}
    {% else %}
      ${created_date}
    {% endif %} ;;
    }

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: is_paid_last_6_months {
    type: yesno
    sql: ${paid_raw} is not null
          and ${paid_raw} <= last_day({% parameter timeframe_end_date %})
          and ${paid_raw} >= date_trunc('month', {% parameter timeframe_end_date %}) - interval '5 month' ;;
  }

  dimension: is_paid_last_1_year {
    type: yesno
    sql: ${paid_raw} is not null
          and ${paid_raw} <= last_day({% parameter timeframe_end_date %})
          and ${paid_raw} >= date_trunc('month', {% parameter timeframe_end_date %}) - interval '11 month' ;;
  }

  dimension: is_failed_automatically {
    type: yesno
    sql: ${status} in ('failed', 'cancelled')
      and ${withdrawal_notifications.is_known_error}
      and ${withdrawal_notifications.notification_type} = 'UPDATE';;
  }

  dimension: is_automated {
    type: yesno
    sql: ${automation_rule_id} > 0 or ${automation_rule_id} = -202;;
    description: "Boolean field indicates whether the withdrawal is automated"
  }

  dimension_group: withdrawal_ended_at {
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
    sql: iff(${payment_method} != 'deel_card' and ${automation_rule_id} = -1,  coalesce(${first_ever_paid_at_raw}, ${first_ever_failed_cancelled_at_raw}, current_timestamp()), null) ;;
  }

  dimension_group: withdrawal_time_elapsed {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_raw} ;;
    sql_end: ${withdrawal_ended_at_raw};;
    description: "Time since withdrawal was created and completed/failed/cancelled"
  }

  dimension_group: between_created_and_paid {
    group_label: "Processing Times"
    type: duration
    intervals: [minute, hour, day, week, month, year]
    sql_start: ${created_raw} ;;
    sql_end: ${paid_raw} ;;
  }

  dimension_group: first_eta {
    type: time
    description: "First ETA notification received date"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_ETA_AT" ;;
  }

  dimension_group: last_succeeded {
    type: time
    description: "Last Date the payment was succesful"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_SUCCEEDED_AT" ;;
  }

  dimension_group: time_to_succeed {
    type: duration
    intervals: [minute, hour, day, week, month, year]
    sql_start: ${TABLE}."FIRST_ETA_AT" ;;
    sql_end: ${TABLE}."LAST_SUCCEEDED_AT" ;;
  }

  dimension: time_to_succeed_bucket {
    type: string
    description: "Buckets grouping time from receiving first ETA notification until payment was succesfull"
    label: "Time to Succeed Bucket"
    case: {
      when: {
        label: "0. Before ETA"
        sql: ${minutes_time_to_succeed} <= 0 ;;
      }
      when: {
        label: "1. 1-5 mins"
        sql: ${minutes_time_to_succeed} <= 5 ;;
      }
      when: {
        label: "2. 5-30 mins"
        sql: ${minutes_time_to_succeed} <= 30 ;;
      }
      when: {
        label: "3. 30-60 mins"
        sql: ${minutes_time_to_succeed} <= 60 ;;
      }
      when: {
        label: "4. 1-6 hs"
        sql: ${hours_time_to_succeed} <= 6 ;;
      }
      when: {
        label: "5. 6-12 hs"
        sql: ${hours_time_to_succeed} <= 12 ;;
      }
      when: {
        label: "6. 12-24 hs"
        sql: ${hours_time_to_succeed} <= 24 ;;
      }
      when: {
        label: "7. 1-2 days"
        sql: ${days_time_to_succeed} <= 2 ;;
      }
      when: {
        label: "8. 3-5 days"
        sql: ${days_time_to_succeed} <= 5 ;;
      }
      when: {
        label: "9. >5 days"
        sql: ${days_time_to_succeed} > 5 ;;
      }
      else: "10. N/A"
    }
  }


  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      withdrawal_id,
      created_date,
      currency,
      withdrawal_amount_usd,
      status,
      payment_method,
      payment_provider,
      first_eta_date,
      last_succeeded_date,
      time_to_succeed_bucket
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_withdrawals {
    type: count_distinct
    sql: ${withdrawal_id};;
    drill_fields: [detail*]
  }

  measure: percent_crypto {
    type: number
    value_format: "0.00%"
    sql: count(distinct case when ${payment_method} = 'coinbase' then ${withdrawal_id} end) / ${count};;
    drill_fields: [detail*]
  }

  measure: count_paid {
    type: count_distinct
    sql: case
          when ${status} = 'paid' then ${withdrawal_id}
        end;;
    drill_fields: [detail*]
  }

  measure: count_cancelled {
    type: count_distinct
    sql: case
            when ${status} = 'cancelled' then ${withdrawal_id}
          end;;
    drill_fields: [detail*]
  }

  measure: count_failed {
    type: count_distinct
    sql: case
            when ${status} = 'failed' then ${withdrawal_id}
          end;;
    drill_fields: [detail*]
  }

  measure: count_automated {
    type: count_distinct
    description: "The number of automated withdrawals"
    sql: ${withdrawal_id};;
    filters: [is_automated: "yes"]
    drill_fields: [detail*]
  }

  measure: count_delayed {
    type: count_distinct
    description: "The number of delayed withdrawals, meaning there's at least one PROVIDER_DELAY notification"
    sql: ${withdrawal_id};;
    filters: [is_delayed: "yes"]
    drill_fields: [detail*]
  }

  measure: count_on_time {
    type: count_distinct
    description: "The number of on time withdrawals, meaning there are no PROVIDER_DELAY notifications"
    sql: ${withdrawal_id};;
    filters: [is_delayed: "no"]
    drill_fields: [detail*]
  }

  measure: count_perfect {
    type: count_distinct
    description: "The number of automated and on time withdrawals"
    sql: ${withdrawal_id};;
    filters: [is_automated: "yes", is_delayed: "no"]
    drill_fields: [detail*]
  }

  measure: count_swift {
    type: count_distinct
    sql: case
          when ${type} = 'swift_code' then ${withdrawal_id}
        end;;
    drill_fields: [detail*]
  }

  measure: count_paysend {
    type: count_distinct
    sql: case
          when ${payment_method} = 'instant_card_transfer' then ${withdrawal_id}
        end;;
    drill_fields: [detail*]
  }

  measure: count_failed_or_cancelled_automatically {
    type: count_distinct
    sql_distinct_key: ${withdrawal_notifications.withdrawal_notification_id} ;;
    sql: case
          when ${is_failed_automatically} = 'yes' then ${withdrawal_id}
        end;;
    drill_fields: [detail*]
    description: "Count withdrawals failed or/and cancelled automatically without manual intervention."
  }

  measure: count_rfi {
    type: count_distinct
    sql: case
          when ${withdrawal_notifications.notification_type} = 'RFI' then ${withdrawal_id}
        end;;
    drill_fields: [detail*]
  }

  measure: sum_withdrawal_amount_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${withdrawal_amount_usd};;
    drill_fields: [detail*]
  }

  measure: avg_withdrawal_amount_usd {
    type: number
    value_format: "$###,###.00"
    sql: ${sum_withdrawal_amount_usd}/${active_contractors};;
    drill_fields: [detail*]
  }

  measure: sum_failed_withdrawal_amount_usd {
    hidden:  yes
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${withdrawal_amount_usd};;
    filters: {
      field: status
      value: "failed"
    }
    drill_fields: [detail*]
  }

  measure: active_contractors {
    type: count_distinct
    sql:  ${withdrawer_profile_id} ;;
    drill_fields: [detail*]
  }

  measure: bad_debt_rate {
    type: number
    value_format: "0.0%"
    sql:  ${sum_failed_withdrawal_amount_usd}* 1.0 /NULLIF(${sum_withdrawal_amount_usd},0) ;;
    drill_fields: [detail*]
  }

  measure: pct_failed_or_canceled_automatically {
    type: number
    value_format: "0.00%"
    sql: ${count_failed_or_cancelled_automatically}*1.0 / NULLIF(${count_cancelled} + ${count_failed}, 0) ;;
    drill_fields: [detail*]
    description: "% of failed or/and cancelled withdrawals automatically in total failed or/and cancelled withdrawal volume."
  }

  measure: pct_unique_withdrawal_on_rfi {
    type: number
    value_format: "0.00%"
    sql: ${count_rfi}*1.0 / NULLIF(${count_distinct_withdrawals}, 0) ;;
    drill_fields: [detail*]
  }

  measure: count_withdrawal_24hs_sla_breached {
    type: sum
    group_label: "Processing times"
    sql:  case when ${minutes_withdrawal_time_elapsed} >1440 then 1 else 0 end ;;
    drill_fields: [detail*]
  }

   measure: count_manual_withdrawal {
    type: sum
    group_label: "Processing times"
    sql:  case when ${payment_method} != 'deel_card' and ${automation_rule_id} = -1 then 1 else 0 end ;;
    drill_fields: [detail*]
  }

  measure: pct_withdrawal_24hs_sla_breached {
    type: number
    group_label: "Processing times"
    label: "% Withdrawal SLA breached(24hs)"
    sql: ${count_withdrawal_24hs_sla_breached} / nullif(${count_manual_withdrawal}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

  measure: avg_time_to_pay_minutes {
    label: "Avg Time to Pay (min)"
    group_label: "Processing times"
    type: average
    sql: ${minutes_between_created_and_paid} ;;
    value_format_name: decimal_1
    description: "Avg Time to Pay (min) - time between created and paid"
  }

  measure: avg_time_to_pay_hours {
    label: "Avg Time to Pay (hs)"
    group_label: "Processing times"
    type: average
    sql: ${hours_between_created_and_paid} ;;
    value_format_name: decimal_1
    description: "Avg Time to Pay (hrs) - time between created and paid"
  }

  measure: p95_time_to_pay_hours {
  type: percentile
  percentile: 95
  sql: ${hours_between_created_and_paid} ;;
  value_format: "0.0"
  description: "P90 Time to Pay (hrs) - time between created and paid"
}

  measure: pct_withdrawal_automated {
    type: number
    description: "Percentage of withdrawals that are automated"
    sql: DIV0(${count_automated}, ${count});;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

  measure: pct_withdrawal_on_time {
    type: number
    description: "Percentage of withdrawals that are on time"
    sql: DIV0(${count_on_time}, ${count});;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

  measure: pct_withdrawal_perfect {
    type: number
    description: "Percentage of withdrawals that are on time and automated"
    sql: DIV0(${count_perfect}, ${count});;
    drill_fields: [detail*]
    value_format: "0.0%"
  }

}

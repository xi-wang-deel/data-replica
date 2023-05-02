view: time_off_policies {
  sql_table_name: "DBT_DEEL_TIME_OFF"."TIME_OFF_POLICIES"
    ;;

  dimension: accrual_unit {
    type: string
    sql: ${TABLE}."ACCRUAL_UNIT" ;;
  }

  dimension: accrual_unit_amount {
    type: number
    sql: ${TABLE}."ACCRUAL_UNIT_AMOUNT" ;;
  }

  dimension: balance_tracking_type {
    type: string
    sql: ${TABLE}."BALANCE_TRACKING_TYPE" ;;
  }

  dimension: can_allow_half_day {
    type: yesno
    sql: ${TABLE}."CAN_ALLOW_HALF_DAY" ;;
  }

  dimension: can_allow_unpaid_time_off {
    type: yesno
    sql: ${TABLE}."CAN_ALLOW_UNPAID_TIME_OFF" ;;
  }

  dimension: can_client_approve {
    type: yesno
    sql: ${TABLE}."CAN_CLIENT_APPROVE" ;;
  }

  dimension: can_direct_manager_approve {
    type: yesno
    sql: ${TABLE}."CAN_DIRECT_MANAGER_APPROVE" ;;
  }

  dimension: can_team_manager_approve {
    type: yesno
    sql: ${TABLE}."CAN_TEAM_MANAGER_APPROVE" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: enable_bank_holidays {
    type: yesno
    sql: ${TABLE}."ENABLE_BANK_HOLIDAYS" ;;
  }

  dimension: enable_pay_out_balance {
    type: yesno
    sql: ${TABLE}."ENABLE_PAY_OUT_BALANCE" ;;
  }

  dimension: entitlement_start_type {
    type: string
    sql: ${TABLE}."ENTITLEMENT_START_TYPE" ;;
  }

  dimension: entitlement_start_unit {
    type: string
    sql: ${TABLE}."ENTITLEMENT_START_UNIT" ;;
  }

  dimension: entitlement_start_unit_amount {
    type: number
    sql: ${TABLE}."ENTITLEMENT_START_UNIT_AMOUNT" ;;
  }

  dimension: entitlement_unit {
    type: string
    sql: ${TABLE}."ENTITLEMENT_UNIT" ;;
  }

  dimension: entitlement_unit_amount {
    type: number
    sql: ${TABLE}."ENTITLEMENT_UNIT_AMOUNT" ;;
  }

  dimension: max_time_off_per_tracking {
    type: number
    sql: ${TABLE}."MAX_TIME_OFF_PER_TRACKING" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: origin_policy_id {
    type: number
    sql: ${TABLE}."ORIGIN_POLICY_ID" ;;
  }

  dimension_group: policy_created {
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
    sql: ${TABLE}."POLICY_CREATED_AT";;
  }

  dimension: policy_id {
    type: number
    sql: ${TABLE}."POLICY_ID" ;;
  }

  dimension: policy_type {
    type: string
    sql: ${TABLE}."POLICY_TYPE" ;;
  }

  dimension: policy_type_id {
    type: number
    sql: ${TABLE}."POLICY_TYPE_ID" ;;
  }

  dimension_group: policy_updated {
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
    sql: ${TABLE}."POLICY_UPDATED_AT";;
  }

  dimension: prorate_first_accrual {
    type: yesno
    sql: ${TABLE}."PRORATE_FIRST_ACCRUAL" ;;
  }

  dimension: requires_attachment_for_time_off {
    type: yesno
    sql: ${TABLE}."REQUIRES_ATTACHMENT_FOR_TIME_OFF" ;;
  }

  dimension: rollover_expiration_unit {
    type: string
    sql: ${TABLE}."ROLLOVER_EXPIRATION_UNIT" ;;
  }

  dimension: rollover_expiration_unit_amount {
    type: number
    sql: ${TABLE}."ROLLOVER_EXPIRATION_UNIT_AMOUNT" ;;
  }

  dimension: rollover_limit_unit_amount {
    type: number
    sql: ${TABLE}."ROLLOVER_LIMIT_UNIT_AMOUNT" ;;
  }

  dimension: rollover_type {
    type: string
    sql: ${TABLE}."ROLLOVER_TYPE" ;;
  }

  dimension: time_off_type_description {
    type: string
    sql: ${TABLE}."TIME_OFF_TYPE_DESCRIPTION" ;;
  }

  dimension: time_off_type_name {
    type: string
    sql: ${TABLE}."TIME_OFF_TYPE_NAME" ;;
  }

  dimension: time_off_type_requires_description_for_time_off {
    type: yesno
    sql: ${TABLE}."TIME_OFF_TYPE_REQUIRES_DESCRIPTION_FOR_TIME_OFF" ;;
  }

  dimension: tracking_cadence {
    type: string
    sql: ${TABLE}."TRACKING_CADENCE" ;;
  }

  dimension_group: tracking_start {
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
    sql: ${TABLE}."TRACKING_START_DATE";;
  }

  dimension: tracking_unit {
    type: string
    sql: ${TABLE}."TRACKING_UNIT" ;;
  }

  dimension: tracking_unit_amount {
    type: number
    sql: ${TABLE}."TRACKING_UNIT_AMOUNT" ;;
  }

  dimension: zero_out_negative_balances_on_rollover {
    type: yesno
    sql: ${TABLE}."ZERO_OUT_NEGATIVE_BALANCES_ON_ROLLOVER" ;;
  }

  measure: count {
    type: count
    drill_fields: [name, time_off_type_name]
  }
}

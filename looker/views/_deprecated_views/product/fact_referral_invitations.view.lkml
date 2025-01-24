view: fact_referral_invitations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_referral_invitations
    -- if prod -- analytics.dbt_product.fact_referral_invitations
    ;;

  dimension_group: claim {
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
    sql: CAST(${TABLE}."CLAIM_DATE" AS TIMESTAMP_NTZ) ;;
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

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
    END ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: demo {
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
    sql: CAST(${TABLE}."DEMO_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eligible_popup_dismissed {
    type: yesno
    sql: ${TABLE}."ELIGIBLE_POPUP_DISMISSED" ;;
  }

  dimension: existing_invitee_id {
    type: number
    sql: ${TABLE}."EXISTING_INVITEE_ID" ;;
  }

  dimension_group: expire {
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
    sql: CAST(${TABLE}."EXPIRE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: gift_country {
    type: string
    sql: ${TABLE}."GIFT_COUNTRY" ;;
  }

  dimension_group: gift_issue {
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
    sql: CAST(${TABLE}."GIFT_ISSUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: gift_order_number {
    type: string
    sql: ${TABLE}."GIFT_ORDER_NUMBER" ;;
  }

  dimension_group: invalid {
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
    sql: CAST(${TABLE}."INVALID_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: invitee_email {
    type: string
    sql: ${TABLE}."INVITEE_EMAIL" ;;
  }

  dimension: invitee_first_name {
    type: string
    sql: ${TABLE}."INVITEE_FIRST_NAME" ;;
  }

  dimension: invitee_last_name {
    type: string
    sql: ${TABLE}."INVITEE_LAST_NAME" ;;
  }

  dimension: invitee_profile_id {
    type: number
    sql: ${TABLE}."INVITEE_PROFILE_ID" ;;
  }

  dimension: inviter_profile_id {
    type: number
    sql: ${TABLE}."INVITER_PROFILE_ID" ;;
  }

  dimension: inviter_email {
    type: string
    sql: ${TABLE}."INVITER_EMAIL" ;;
  }

  dimension: inviter_type {
    type: string
    sql: ${TABLE}."INVITER_TYPE" ;;
  }

  dimension_group: notified {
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
    sql: CAST(${TABLE}."NOTIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: qualify {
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
    sql: CAST(${TABLE}."QUALIFY_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: referrals_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."REFERRALS_ID" ;;
  }

  dimension: reward_amount {
    type: number
    sql: ${TABLE}."REWARD_AMOUNT" ;;
  }

  dimension_group: signup {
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
    sql: CAST(${TABLE}."SIGNUP_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: status_description {
    type: string
    sql: ${TABLE}."STATUS_DESCRIPTION" ;;
  }

  dimension: suspicious_existing_invitee {
    type: yesno
    sql: ${TABLE}."SUSPICIOUS_EXISTING_INVITEE" ;;
  }

  dimension: suspicious_many_eligible {
    type: yesno
    sql: ${TABLE}."SUSPICIOUS_MANY_ELIGIBLE" ;;
  }

  dimension: suspicious_too_fast {
    type: yesno
    sql: ${TABLE}."SUSPICIOUS_TOO_FAST" ;;
  }

  dimension: clients_with_1_contract {
    type: number
    sql: ${TABLE}."CLIENTS_WITH_1_CONTRACT" ;;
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

  set: detail {
    fields: [
      inviter_email,
      inviter_type,
      invitee_email,
      created_raw,
      source,
      status,
      demo_raw,
      suspicious_existing_invitee,
      suspicious_many_eligible,
      suspicious_too_fast
    ]
  }

  dimension: referral_2_has_reward {
    type: string
    sql: ${TABLE}."REFERRAL_2_HAS_REWARD" ;;
  }


##### MEASURES #####


  measure: referrals_2_paid_rewards {
    type: number
    sql: sum(${TABLE}."PAID_REWARDS") ;;
  }

  measure: referrals_2_pending_rewards {
    type: number
    sql: sum(${TABLE}."PENDING_REWARDS") ;;
  }

  measure: referrals_2_total_rewards {
    type: number
    sql: sum(${TABLE}."TOTAL_REWARDS") ;;
  }

  measure: referrals_2_with_rewards {
    type: count_distinct
    sql: case when ${referral_2_has_reward} is not null then ${inviter_profile_id} end ;;
  }

  measure: invited {
    type: count
    drill_fields: [detail*]
  }

  measure: invalid {
    type: sum
    sql:
      case
        when ${status} = 'INVALID' then 1 end ;;
    drill_fields: [detail*]
  }

  measure: booked_demo {
    type: sum
    sql:
      case
        when ${TABLE}."DEMO_DATE" is not null
        and ${status} != 'INVALID'
          then 1
      end ;;
    drill_fields: [detail*]
  }


  measure: signed_up {
    type: sum
    sql:
      case
        when ${invitee_profile_id} is not null
        and ${status} != 'INVALID'
          then 1
      end ;;
    drill_fields: [detail*]
  }

  measure: qualified {
    type: sum
    sql:
      case
        when ${qualify_date} is not null
        and ${status} != 'INVALID'
          then 1
      end ;;
    drill_fields: [detail*]
  }


  measure: gift_issued {
    type: sum
    sql:
      case
        when ${gift_issue_date} is not null
        and ${status} != 'INVALID'
          then 1
      end ;;
    drill_fields: [detail*]
  }

  measure: unique_inviters {
    type: count_distinct
    precision: 2
    sql: ${TABLE}."INVITER_PROFILE_ID" ;;
  }

  measure: ratio_invited_demo {
    type: number
    value_format_name: percent_2
    sql: ${booked_demo}/NULLIF(${invited},0) ;;
  }

  measure: ratio_invited_signedup {
    type: number
    value_format_name: percent_2
    sql: ${signed_up}/NULLIF(${invited},0) ;;
  }

  measure: ratio_invited_qualified {
    type: number
    value_format_name: percent_2
    sql: ${qualified}/NULLIF(${invited},0) ;;
  }

}

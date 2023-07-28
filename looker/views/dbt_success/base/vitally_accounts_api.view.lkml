view: vitally_accounts_api {
  sql_table_name: "DBT_SUCCESS"."VITALLY_ACCOUNTS_API" ;;

  dimension: account_executive_id {
    type: string
    sql: ${TABLE}."ACCOUNT_EXECUTIVE_ID" ;;
  }
  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }
  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }
  dimension: account_owner_id {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER_ID" ;;
  }
  dimension_group: churned {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CHURNED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }
  dimension: csm_id {
    type: string
    sql: ${TABLE}."CSM_ID" ;;
  }
  dimension: eors_first_pay_cycle {
    type: number
    sql: ${TABLE}."EORS_FIRST_PAY_CYCLE" ;;
  }
  dimension_group: first_seen {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_SEEN_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: handoff_tier {
    type: string
    sql: ${TABLE}."HANDOFF_TIER" ;;
  }
  dimension: has_csm_received_in_last_30_d {
    type: yesno
    sql: ${TABLE}."HAS_CSM_RECEIVED_IN_LAST_30D" ;;
  }
  dimension: has_csm_sent_in_last_30_d {
    type: yesno
    sql: ${TABLE}."HAS_CSM_SENT_IN_LAST_30D" ;;
  }
  dimension: has_responded_in_last_30_d {
    type: yesno
    sql: ${TABLE}."HAS_RESPONDED_IN_LAST_30D" ;;
  }
  dimension: health_score {
    type: number
    sql: ${TABLE}."HEALTH_SCORE" ;;
  }
  dimension: hris_first_pay_cycle {
    type: number
    sql: ${TABLE}."HRIS_FIRST_PAY_CYCLE" ;;
  }
  dimension: ics_first_pay_cycle {
    type: number
    sql: ${TABLE}."ICS_FIRST_PAY_CYCLE" ;;
  }
  dimension: initial_mrr {
    type: number
    sql: ${TABLE}."INITIAL_MRR" ;;
  }
  dimension: is_contacted_in_last_30_d {
    type: yesno
    sql: ${TABLE}."IS_CONTACTED_IN_LAST_30D" ;;
  }
  dimension: is_onboarding_abandoned {
    type: yesno
    sql: ${TABLE}."IS_ONBOARDING_ABANDONED" ;;
  }
  dimension: is_organization_churned_vitally {
    type: yesno
    sql: ${TABLE}."IS_ORGANIZATION_CHURNED_VITALLY" ;;
  }
  dimension_group: last_csm_message_received {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_CSM_MESSAGE_RECEIVED_AT" ;;
  }
  dimension_group: last_csm_message_sent {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."LAST_CSM_MESSAGE_SENT_AT" ;;
  }
  dimension_group: last_inbound_message {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LAST_INBOUND_MESSAGE_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: last_outbound_message {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LAST_OUTBOUND_MESSAGE_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: last_seen {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LAST_SEEN_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: mrr {
    type: number
    sql: ${TABLE}."MRR" ;;
  }
  dimension_group: next_renewal {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."NEXT_RENEWAL_DATE" ;;
  }
  dimension: nps_detractor_count {
    type: number
    sql: ${TABLE}."NPS_DETRACTOR_COUNT" ;;
  }
  dimension: nps_passive_count {
    type: number
    sql: ${TABLE}."NPS_PASSIVE_COUNT" ;;
  }
  dimension: nps_promoter_count {
    type: number
    sql: ${TABLE}."NPS_PROMOTER_COUNT" ;;
  }
  dimension: nps_score {
    type: number
    sql: ${TABLE}."NPS_SCORE" ;;
  }
  dimension_group: obm_assigned {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OBM_ASSIGNED_DATE" ;;
  }
  dimension: obm_email {
    type: string
    sql: ${TABLE}."OBM_EMAIL" ;;
  }
  dimension: obm_manager_email {
    type: string
    sql: ${TABLE}."OBM_MANAGER_EMAIL" ;;
  }
  dimension_group: onboarding_abandonment {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ONBOARDING_ABANDONMENT_DATE" ;;
  }
  dimension_group: onboarding_check_list_completed {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."ONBOARDING_CHECK_LIST_COMPLETED_AT" ;;
  }
  dimension_group: onboarding_complete {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ONBOARDING_COMPLETE_DATE" ;;
  }
  dimension: onboarding_status {
    type: string
    sql: ${TABLE}."ONBOARDING_STATUS" ;;
  }
  dimension: organization_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: poc_profile_id {
    type: number
    sql: ${TABLE}."POC_PROFILE_ID" ;;
  }
  dimension: pts_target_active_contracts {
    type: number
    sql: ${TABLE}."PTS_TARGET_ACTIVE_CONTRACTS" ;;
  }
  dimension_group: pts_target_first_payment {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PTS_TARGET_FIRST_PAYMENT_DATE" ;;
  }
  dimension: sf_csm_email {
    type: string
    sql: ${TABLE}."SF_CSM_EMAIL" ;;
  }
  dimension: sf_csm_id {
    type: string
    sql: ${TABLE}."SF_CSM_ID" ;;
  }
  dimension: sf_csm_name {
    type: string
    sql: ${TABLE}."SF_CSM_NAME" ;;
  }
  dimension: shield_first_pay_cycle {
    type: number
    sql: ${TABLE}."SHIELD_FIRST_PAY_CYCLE" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension: trial_end_date {
    type: yesno
    sql: ${TABLE}."TRIAL_END_DATE" ;;
  }
  dimension: user_count {
    type: number
    sql: ${TABLE}."USER_COUNT" ;;
  }
  measure: count {
    type: count
    drill_fields: [account_name, sf_csm_name]
  }
}

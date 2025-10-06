view: fact_referral_invitations {
  sql_table_name:
   -- if dev -- dev_analytics.product_growth.fact_referral_invitations
   -- if prod -- analytics.product_growth.fact_referral_invitations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:02/25/25;;
## Updated date:02/25/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: referral_invitation_id {
    type: string
    sql: ${TABLE}.referral_invitation_id ;;
    primary_key: yes
    description: "ID of the referral invitation."
  }

  dimension: inviter_profile_id {
    type: string
    sql: ${TABLE}.inviter_profile_id ;;
    description: "ID of the profile that sent the referral invitation."
  }

  dimension: invitee_profile_id {
    type: string
    sql: ${TABLE}.invitee_profile_id ;;
    description: "ID of the profile that received the referral invite."
  }

  dimension: existing_invitee_id {
    type: string
    sql: ${TABLE}.existing_invitee_id ;;
    description: "ID of an existing invitee."
  }

  dimension: inviter_full_name {
    type: string
    sql: ${TABLE}.inviter_full_name ;;
    description: "Full name of the inviter."
  }

  dimension: inviter_email {
    type: string
    sql: ${TABLE}.inviter_email ;;
    description: "Email address of the inviter."
  }

  dimension: inviter_profile_type {
    type: string
    sql: ${TABLE}.inviter_profile_type ;;
    description: "Type of profile associated with the inviter e.g. client, contractor."
  }

  dimension: inviter_profile_category {
    type: string
    sql: ${TABLE}.inviter_profile_category ;;
    description: "Category of the inviter's profile, e.g. client, worker."
  }

  dimension: invitee_full_name {
    type: string
    sql: ${TABLE}.invitee_full_name ;;
    description: "Full name of the invitee."
  }

  dimension: invitee_email {
    type: string
    sql: ${TABLE}.invitee_email ;;
    description: "Email address of the invitee."
  }

  dimension: referral_status {
    type: string
    sql: ${TABLE}.referral_status ;;
    description: "Current status of the referral (e.g. pending, in_progress, done etc)."
  }

  dimension: referral_status_description {
    type: string
    sql: ${TABLE}.referral_status_description ;;
    description: "Additional details explaining the referral status."
  }

  dimension: referral_source {
    type: string
    sql: ${TABLE}.referral_source ;;
    description: "Origin of the referral (e.g. email, social_media)."
  }

  dimension: gift_card_code {
    type: string
    sql: ${TABLE}.gift_card_code ;;
    description: "Code for the gift card."
  }

  dimension: gift_country_code {
    type: string
    sql: ${TABLE}.gift_country_code ;;
    description: "Country code for the gift associated with the referral."
  }

  dimension: gift_country_name {
    type: string
    sql: ${TABLE}.gift_country_name ;;
    description: "Name of the country where the gift was issued."
  }

  dimension: admin_link {
    type: string
    sql: ${TABLE}.admin_link ;;
    description: "Deel Admin link to view referral invitation details."
  }

  dimension: reward_count {
    type: number
    sql: ${TABLE}.reward_count ;;
    description: "Total number of rewards associated with the referral invitation."
  }

  dimension: paid_reward_count {
    type: number
    sql: ${TABLE}.paid_reward_count ;;
    description: "Number of rewards with a status of paid"
  }

  dimension: pending_reward_count {
    type: number
    sql: ${TABLE}.pending_reward_count ;;
    description: "Number of rewards with a status of pending"
  }

  dimension: total_rewards_amount {
    type: number
    sql: ${TABLE}.total_rewards_amount ;;
    description: "Total amount USD of all rewards associated with the referral."
  }

  dimension: total_paid_rewards_amount {
    type: number
    sql: ${TABLE}.total_paid_rewards_amount ;;
    description: "Total amount USD of rewards that have been paid."
  }

  dimension: total_pending_rewards_amount {
    type: number
    sql: ${TABLE}.total_pending_rewards_amount ;;
    description: "Total amount USD of rewards that are pending."
  }

  dimension: is_suspicious {
    type: yesno
    sql: ${TABLE}.is_suspicious ;;
    description: "Indicates if any suspicious activity is detected in the referral."
  }

  dimension: is_suspicious_existing_invitee {
    type: yesno
    sql: ${TABLE}.is_suspicious_existing_invitee ;;
    description: "Indicates if the invitee user exists with the same full name & birth date."
  }

  dimension: is_suspicious_many_eligible {
    type: yesno
    sql: ${TABLE}.is_suspicious_many_eligible ;;
    description: "Indicates if multiple eligible referrals were detected from the same inviter. (>= 5 “Eligible for a Gift” in 30 days)"
  }

  dimension: is_suspicious_too_fast {
    type: yesno
    sql: ${TABLE}.is_suspicious_too_fast ;;
    description: "Indicates if the referral became eligible in less than 7 days."
  }

  dimension: is_eligible_popup_dismissed {
    type: yesno
    sql: ${TABLE}.is_eligible_popup_dismissed ;;
    description: "Indicates whether the invitee dismissed the referral eligibility popup."
  }

  dimension_group: claim_date {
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
    sql: ${TABLE}.claim_date ;;
    description: "Date when the referral reward was claimed."
  }

  dimension_group: expire_date {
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
    sql: ${TABLE}.expire_date ;;
    description: "Date when the referral invite expires."
  }

  dimension_group: invalid_date {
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
    sql: ${TABLE}.invalid_date ;;
    description: "Date when the referral was marked as invalid."
  }

  dimension_group: signup_date {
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
    sql: ${TABLE}.signup_date ;;
    description: "Date when the invitee signed up."
  }

  dimension_group: demo_date {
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
    sql: ${TABLE}.demo_date ;;
    description: "Date when the invitee attended a demo."
  }

  dimension_group: gift_issue_date {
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
    sql: ${TABLE}.gift_issue_date ;;
    description: "Date when the gift reward was issued."
  }

  dimension_group: qualify_date {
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
    sql: ${TABLE}.qualify_date ;;
    description: "Date when the referral invitation is done.."
  }

  dimension_group: notified_at {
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
    sql: ${TABLE}.notified_at ;;
    description: "Timestamp of when the invitee was first notified."
  }

  dimension_group: last_notified_at {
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
    sql: ${TABLE}.last_notified_at ;;
    description: "Timestamp of the most recent notification sent."
  }

  dimension_group: referral_created_at {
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
    sql: ${TABLE}.referral_created_at ;;
    description: "Timestamp when the referral invitation was created."
  }

  dimension_group: referral_updated_at {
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
    sql: ${TABLE}.referral_updated_at ;;
    description: "Timestamp of the last update to the referral invitation record."
  }

#}

#}

#################
#--- MEASURES---#
#################

#{
  measure: count_table_entries {
    type: count
    description: "Count of entries in the table"
    value_format_name: decimal_0
  }
}
#}

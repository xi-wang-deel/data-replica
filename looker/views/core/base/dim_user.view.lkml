access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: dim_user {
  sql_table_name:
    -- if dev -- dev_analytics.core.dim_user
    -- if prod -- analytics.core.dim_user
    ;;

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

  dimension: email {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension_group: logged_out {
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
    sql: CAST(${TABLE}."LOGGED_OUT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: resetted {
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
    sql: CAST(${TABLE}."RESETTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: mfa_first_enabled_at {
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
    sql: ${TABLE}.mfa_first_enabled_at ;;
  }


  dimension: signup_route {
    type: string
    sql: ${TABLE}."SIGNUP_ROUTE" ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: other_source_input {
    type: string
    sql: ${TABLE}."OTHER_SOURCE_INPUT" ;;
  }

  dimension: totp_secret {
    required_access_grants: [can_access_pii_data]
    description: "This field is populated when the user has set up a 2MFA password."
    type: string
    sql: ${TABLE}."TOTP_SECRET" ;;
  }

  dimension: totp_used_and_then_disabled {
    description: "This field indicates if the users have set the 2FA password, but then they disabled it. It gets data from the snapshots."
    type: string
    sql: ${TABLE}."TOTP_USED_AND_THEN_DISABLED" ;;
  }

  dimension: last_login_method {
    description: "What kind of method the user used to login - google, totp, okta, password (as of now)"
    type: string
    sql: ${TABLE}."LAST_LOGIN_METHOD" ;;
  }

  dimension: preferred_language {
    description: "What language the user has chosen for the Deel App"
    type: string
    sql: ${TABLE}."PREFERRED_LANGUAGE" ;;
  }

  dimension: can_fallback_to_email_otp {
    description: "If there is a problem with the MFA, the user can fallback to email authentification"
    type: string
    sql: ${TABLE}."CAN_FALLBACK_TO_EMAIL_OTP" ;;
  }

  dimension_group: last_login_timestamp {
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
    sql: CAST(${TABLE}."LAST_LOGIN_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: logged_in_the_last_90_days {
    description: "What kind of method the user used to login - google, totp, okta, password (as of now)"
    type: string
    sql: case when datediff(day,${last_login_timestamp_date},current_date) <= 90 then true else false end ;;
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

  dimension: is_blocked {
    type: yesno
    label: "Is Blocked"
    sql: ${TABLE}."IS_BLOCKED" ;;
  }

  dimension: user_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: number_unique_profiles {
    type: number
    sql: ${TABLE}."UNIQUE_PROFILES_PER_USER" ;;
  }

  dimension_group: verified {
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
    sql: CAST(${TABLE}."VERIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: first_deployment_users_filter {
    type: string
    label: "Is users part of first MFA deployment - 1%"
    sql: case when right(${user_id},2) = '00' then true else false end ;;
    drill_fields: []
  }

  dimension: second_deployment_users_filter {
    type: string
    label: "Is user part of second MFA deployment - 10%"
    sql: case when right(${user_id},2) between '00' and '09' then true else false end ;;
    drill_fields: []
  }

  dimension: third_deployment_users_filter {
    type: string
    label: "Is user part of third MFA deployment - 50%"
    sql: case when right(${user_id},2) between '00' and '49' then true else false end ;;
    drill_fields: []
  }

  dimension: fourth_deployment_users_filter {
    type: string
    label: "Is user part of fourth MFA deployment - 75%"
    sql: case when right(${user_id},2) between '00' and '74' then true else false end ;;
    drill_fields: []
  }

  dimension: user_contract_classifier {
    type: string
    label: "User Contract Classifier Contractor/EOR"
    description: "This metric shows the active/inactive contractors with active/inactive EOR contracts at the same time"
    sql: ${TABLE}."USER_CONTRACT_CLASSIFIER" ;;
  }

  dimension: backup_email {
    required_access_grants: [can_access_pii_data]
    type: string
    description: "The email address of the backup email for the user"
    sql: ${TABLE}."BACKUP_EMAIL" ;;
  }

  dimension: is_backup_email_verified {
    type: yesno
    description: "Boolean value to check if the backup email has been verified or not"
    sql: ${TABLE}."IS_BACKUP_EMAIL_VERIFIED" ;;
  }

  dimension: was_seed_user_in_survey {
    type: yesno
    description: "Boolean value to check if the user was in original release of Top Nav"
    sql: ${TABLE}."WAS_SEED_USER_USED_IN_SURVEY" ;;
  }

  dimension: was_amplitude_user_used_in_survey {
    type: yesno
    description: "Boolean value to check if the user saw the new Top Nav release"
    sql: ${TABLE}."WAS_AMPLITUDE_USER_USED_IN_SURVEY" ;;
  }

  dimension: has_2fa {
    type: yesno
    description: "Boolean value to check if the user has activated 2 Factor Authentication"
    sql: ${TABLE}.has_2fa ;;
  }

  dimension: has_mfa {
    type: yesno
    description: "Boolean value to check if the user has activated Mobile App 2 Factor Authentication"
    sql: ${TABLE}.has_mfa ;;
  }

  dimension_group: backup_email_verified_at {
    type: time
    description: "The exact timestamp at which the backup email has been verified."
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."BACKUP_EMAIL_VERIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: users_with_2mfa_enabled {
    type: count_distinct
    sql: case when ${totp_secret} is not null then ${user_id} end ;;
    drill_fields: []
  }

  measure: users_with_2mfa_enabled_ratio {
    type: number
    label: "2MFA enabled users over Total users"
    value_format: "0.0%"
    sql: ${users_with_2mfa_enabled} / ${count} ;;
    drill_fields: []
  }

  measure: total_users_which_used_MFA{
    type: count_distinct
    sql: case when ${totp_used_and_then_disabled} is not null then ${user_id} end ;;
    drill_fields: []
  }

  measure: total_users_which_used_MFA_ratio {
    type: number
    label: "Total Users which Used MFA - ratio"
    value_format: "0.0%"
    sql: ${total_users_which_used_MFA} / ${count} ;;
    drill_fields: []
  }

  measure: users_which_disabled_mfa {
    type: count_distinct
    filters: [totp_used_and_then_disabled: "True"]
    sql: ${user_id} ;;
    drill_fields: []
  }

  measure: users_which_disabled_mfa_ratio {
    type: number
    label: "Users which disabled MFA over Total MFA users - ratio"
    value_format: "0.0%"
    sql: ${users_which_disabled_mfa} / ${total_users_which_used_MFA} ;;
    drill_fields: []
  }

  measure: fallback_users {
    type: count_distinct
    filters: [can_fallback_to_email_otp: "True", totp_secret: "-NULL"]
    sql: ${user_id}  ;;
    drill_fields: []
  }

  measure: fallback_users_out_of_total_users {
    type: number
    label: "Fallback Users out of Tltal Users"
    value_format: "0.0%"
    sql: ${fallback_users} / ${count} ;;
    drill_fields: []
  }
}

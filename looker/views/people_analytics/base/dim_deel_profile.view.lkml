view: dim_deel_profile {
  sql_table_name: dbt_employees.dim_deel_profile ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:03/18/24;;
## Updated date:03/18/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Primary key"
  }

  dimension: profile_uuid {
    type: string
    sql: ${TABLE}.profile_uuid ;;
    description: ""
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: ""
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: ""
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: ""
  }

  dimension: is_employee {
    type: yesno
    sql: ${TABLE}.is_employee ;;
    description: ""
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: ""
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: ""
  }

  dimension: domain {
    type: string
    sql: ${TABLE}.domain ;;
    description: ""
  }

  dimension: domain_type {
    type: string
    sql: ${TABLE}.domain_type ;;
    description: ""
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: ""
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: ""
  }

  dimension: kyc {
    type: string
    sql: ${TABLE}.kyc ;;
    description: ""
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: ""
  }

  dimension: is_compliance_review_confirmed {
    type: yesno
    sql: ${TABLE}.is_compliance_review_confirmed ;;
    description: ""
  }

  dimension: first_time_invoice_review_status {
    type: string
    sql: ${TABLE}.first_time_invoice_review_status ;;
    description: ""
  }

  dimension: has_accepted_get_hired_program {
    type: yesno
    sql: ${TABLE}.has_accepted_get_hired_program ;;
    description: ""
  }

  dimension: last_organization_id {
    type: number
    sql: ${TABLE}.last_organization_id ;;
    description: ""
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}.timezone ;;
    description: ""
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: ""
  }

  dimension: middle_name {
    type: string
    sql: ${TABLE}.middle_name ;;
    description: ""
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: ""
  }

  dimension: username {
    type: string
    sql: ${TABLE}.username ;;
    description: ""
  }

  dimension_group: birth_date {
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
    sql: ${TABLE}.birth_date ;;
    description: ""
  }

  dimension: age {
    type: number
    sql: ${TABLE}.age ;;
    description: ""
  }

  dimension: age_bracket {
    type: string
    sql: ${TABLE}.age_bracket ;;
    description: ""
  }

  dimension: age_bracket_year {
    type: string
    sql: ${TABLE}.age_bracket_year ;;
    description: ""
  }

  dimension: citizen_country {
    type: string
    sql: ${TABLE}.citizen_country ;;
    description: ""
  }

  dimension: residential_country {
    type: string
    sql: ${TABLE}.residential_country ;;
    description: ""
  }

  dimension: tax_residence_country {
    type: string
    sql: ${TABLE}.tax_residence_country ;;
    description: ""
  }

  dimension: residential_province {
    type: string
    sql: ${TABLE}.residential_province ;;
    description: ""
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: ""
  }

  dimension: street {
    type: string
    sql: ${TABLE}.street ;;
    description: ""
  }

  dimension: zip {
    type: string
    sql: ${TABLE}.zip ;;
    description: ""
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}.phone_number ;;
    description: ""
  }

  dimension: legal_company_name {
    type: string
    sql: ${TABLE}.legal_company_name ;;
    description: ""
  }

  dimension: company_country {
    type: string
    sql: ${TABLE}.company_country ;;
    description: ""
  }

  dimension: company_province {
    type: string
    sql: ${TABLE}.company_province ;;
    description: ""
  }

  dimension: company_city {
    type: string
    sql: ${TABLE}.company_city ;;
    description: ""
  }

  dimension: company_zip {
    type: string
    sql: ${TABLE}.company_zip ;;
    description: ""
  }

  dimension: company_street {
    type: string
    sql: ${TABLE}.company_street ;;
    description: ""
  }

  dimension: company_timezone {
    type: string
    sql: ${TABLE}.company_timezone ;;
    description: ""
  }

  dimension: company_type {
    type: string
    sql: ${TABLE}.company_type ;;
    description: ""
  }

  dimension: company_tax_id {
    type: string
    sql: ${TABLE}.company_tax_id ;;
    description: ""
  }

  dimension: company_personal_citizen {
    type: string
    sql: ${TABLE}.company_personal_citizen ;;
    description: ""
  }

  dimension: company_personal_id_type {
    type: string
    sql: ${TABLE}.company_personal_id_type ;;
    description: ""
  }

  dimension: company_personal_id {
    type: string
    sql: ${TABLE}.company_personal_id ;;
    description: ""
  }

  dimension: last_saas_revenue_date {
    type: date
    sql: ${TABLE}.last_saas_revenue_date ;;
    description: ""
  }

  dimension: is_churn {
    type: yesno
    sql: ${TABLE}.is_churn ;;
    description: ""
  }

  dimension_group: last_paid_invoice {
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
    sql: ${TABLE}.last_paid_invoice ;;
    description: ""
  }

  dimension: last_sf_contact_id {
    type: string
    sql: ${TABLE}.last_sf_contact_id ;;
    description: ""
  }

  dimension: team_status {
    type: string
    sql: ${TABLE}.team_status ;;
    description: ""
  }

  dimension: org_status {
    type: string
    sql: ${TABLE}.org_status ;;
    description: ""
  }

  dimension: team_role_latest {
    type: string
    sql: ${TABLE}.team_role_latest ;;
    description: ""
  }

  dimension: org_role_latest {
    type: string
    sql: ${TABLE}.org_role_latest ;;
    description: ""
  }

  dimension_group: last_login {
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
    sql: ${TABLE}.last_login ;;
    description: ""
  }

  dimension: is_opportunity_with_that_domain {
    type: yesno
    sql: ${TABLE}.is_opportunity_with_that_domain ;;
    description: ""
  }

  dimension: is_first_profile_with_domain {
    type: yesno
    sql: ${TABLE}.is_first_profile_with_domain ;;
    description: ""
  }

  dimension: is_self_signup {
    type: yesno
    sql: ${TABLE}.is_self_signup ;;
    description: ""
  }

  dimension: days_from_dispute_to_cdd1_approval {
    type: number
    sql: ${TABLE}.days_from_dispute_to_cdd1_approval ;;
    description: ""
  }

  dimension_group: cdd1_approval_date {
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
    sql: ${TABLE}.cdd1_approval_date ;;
    description: ""
  }

  dimension_group: first_client_invoice_at {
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
    sql: ${TABLE}.first_client_invoice_at ;;
    description: ""
  }

  dimension_group: last_email_login_at {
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
    sql: ${TABLE}.last_email_login_at ;;
    description: ""
  }

  dimension_group: email_onboarded_at {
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
    sql: ${TABLE}.email_onboarded_at ;;
    description: ""
  }

  dimension: onboarding_status {
    type: string
    sql: ${TABLE}.onboarding_status ;;
    description: ""
  }

  dimension: card_user_id {
    type: number
    sql: ${TABLE}.card_user_id ;;
    description: ""
  }

  dimension: is_deel_card_user {
    type: yesno
    sql: ${TABLE}.is_deel_card_user ;;
    description: ""
  }

  dimension_group: got_deel_card_at {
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
    sql: ${TABLE}.got_deel_card_at ;;
    description: ""
  }

  dimension: has_active_deel_card {
    type: yesno
    sql: ${TABLE}.has_active_deel_card ;;
    description: ""
  }

  dimension: is_active_deel_card_user {
    type: yesno
    sql: ${TABLE}.is_active_deel_card_user ;;
    description: ""
  }

  dimension: total_advances {
    type: number
    sql: ${TABLE}.total_advances ;;
    description: ""
  }

  dimension: advance_user_type {
    type: string
    sql: ${TABLE}.advance_user_type ;;
    description: ""
  }

  dimension: preferred_withdrawal_method {
    type: string
    sql: ${TABLE}.preferred_withdrawal_method ;;
    description: ""
  }

  dimension: preferred_withdrawal_currency {
    type: string
    sql: ${TABLE}.preferred_withdrawal_currency ;;
    description: ""
  }

  dimension: total_contractor_uploaded_files {
    type: number
    sql: ${TABLE}.total_contractor_uploaded_files ;;
    description: ""
  }

  dimension: user_source_type {
    type: string
    sql: ${TABLE}.user_source_type ;;
    description: ""
  }

  dimension: is_contractor_blocked {
    type: yesno
    sql: ${TABLE}.is_contractor_blocked ;;
    description: ""
  }

  dimension_group: profile_blocked_at {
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
    sql: ${TABLE}.profile_blocked_at ;;
    description: ""
  }

  dimension_group: archived_at {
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
    sql: ${TABLE}.archived_at ;;
    description: ""
  }

  dimension: employee_has_contractor_profile {
    type: yesno
    sql: ${TABLE}.employee_has_contractor_profile ;;
    description: ""
  }

  dimension: is_deel_community_user {
    type: yesno
    sql: ${TABLE}.is_deel_community_user ;;
    description: ""
  }

  dimension: is_deel_hr_enabled {
    type: yesno
    sql: ${TABLE}.is_deel_hr_enabled ;;
    description: ""
  }

  dimension: is_global_payroll_enabled {
    type: yesno
    sql: ${TABLE}.is_global_payroll_enabled ;;
    description: ""
  }

  dimension: is_eligible_for_advance {
    type: yesno
    sql: ${TABLE}.is_eligible_for_advance ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

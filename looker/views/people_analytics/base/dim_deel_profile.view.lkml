view: dim_deel_profile {
  sql_table_name: 
   -- if dev -- people_dev_analytics.dbt_employees.dim_deel_profile
   -- if prod -- people_analytics.dbt_employees.dim_deel_profile
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:03/18/24;;
## Updated date:08/20/24;;
## Description:'Table with dimensions for the Deel Profiles regarding Deel Internal Workers. One user can have multiple profiles. Profiles are typically clients, contractors, EOR, direct_employee.';;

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
    type: number
    primary_key: yes
    sql: ${TABLE}.profile_id ;;
    description: "The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app"
  }

  dimension: profile_uuid {
    type: string
    sql: ${TABLE}.profile_uuid ;;
    description: "Front-end id used in the app for user profiles, that uniquely corresponds to a profile_id 
which is used in the back-end"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: ""
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}.team_id ;;
    description: ""
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: ""
  }

  dimension: is_worker {
    type: yesno
    sql: ${TABLE}.is_worker ;;
    description: "Boolean indicating if the profile is from a worker"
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
    description: "user email address (not being used anymore)"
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
    description: "generated full name"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "The user's country"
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
    description: "indicates if the profile has been reviewed by compliance team and approved/rejected"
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
    description: "First name"
  }

  dimension: middle_name {
    type: string
    sql: ${TABLE}.middle_name ;;
    description: "Middle name"
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Last name/ surname / family name"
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
    description: "Date of birth"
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
    description: "The user's city"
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
    description: "phone number"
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

  dimension: is_auto_withdraw_enabled {
    type: yesno
    sql: ${TABLE}.is_auto_withdraw_enabled ;;
    description: "when true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds"
  }

  dimension: last_saas_revenue_date {
    type: date
    sql: ${TABLE}.last_saas_revenue_date ;;
    description: ""
  }

  dimension: is_churn {
    type: yesno
    sql: ${TABLE}.is_churn ;;
    description: "True/False - if its a client profile and the last payment was made more than 2 months ago then it is considered churned"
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
    description: "Timestamp of the last paid invoice (only consider type PAYMENT)"
  }

  dimension: last_sf_contact_id {
    type: string
    sql: ${TABLE}.last_sf_contact_id ;;
    description: "Last salesforce contract id"
  }

  dimension: team_status {
    type: string
    sql: ${TABLE}.team_status ;;
    description: "The status of the team belonging. Accepted values are team_member, no_team, team_owner (manager)"
  }

  dimension: org_status {
    type: string
    sql: ${TABLE}.org_status ;;
    description: "The status of the organization belonging. Accepted values are org_member, org_owner, no_org"
  }

  dimension: team_role_latest {
    type: string
    sql: ${TABLE}.team_role_latest ;;
    description: ""
  }

  dimension: org_role_latest {
    type: string
    sql: ${TABLE}.org_role_latest ;;
    description: "Dimension that identifies the organization role assigned to an user profile based on the latest role held (both 'Normal' and 'Organization_Admin' items)"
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
    description: "timestamp of last login attempt"
  }

  dimension: is_opportunity_with_that_domain {
    type: yesno
    sql: ${TABLE}.is_opportunity_with_that_domain ;;
    description: ""
  }

  dimension: is_first_profile_with_domain {
    type: yesno
    sql: ${TABLE}.is_first_profile_with_domain ;;
    description: "True/False - checks if this is the first profile for this domain"
  }

  dimension: is_self_signup {
    type: yesno
    sql: ${TABLE}.is_self_signup ;;
    description: "True/False - checks if the profile was self signed up. To be True, the check has to pass the following conditions domain_type = 'professional_domain' and team_status in ('no_team', 'team_owner') and org_status in ('no_org', 'org_owner') and is_opportunity_with_that_domain = false and is_first_profile_with_domain = true"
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
    description: "The first instance when the user pays or gets paid through Deel"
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
    description: "Last login date per email"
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
    description: "Date when an email started to use the platform or was deemed Onboarded"
  }

  dimension: onboarding_status {
    type: string
    sql: ${TABLE}.onboarding_status ;;
    description: "The onboarding status of each user profile."
  }

  dimension: card_user_id {
    type: number
    sql: ${TABLE}.card_user_id ;;
    description: "Deel card user id"
  }

  dimension: is_deel_card_user {
    type: yesno
    sql: ${TABLE}.is_deel_card_user ;;
    description: "Is the profile using a Deel card"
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
    description: "Timestamp of when the profile got its Deel card"
  }

  dimension: has_active_deel_card {
    type: yesno
    sql: ${TABLE}.has_active_deel_card ;;
    description: "Does the profile have a Deel card and have at least one active Deel card"
  }

  dimension: is_active_deel_card_user {
    type: yesno
    sql: ${TABLE}.is_active_deel_card_user ;;
    description: "Does the profile have a Deel card, have at least one active Deel card, and at least one card transaction is approved"
  }

  dimension: total_advances {
    type: number
    sql: ${TABLE}.total_advances ;;
    description: "Total number of received advances for the profile"
  }

  dimension: advance_user_type {
    type: string
    sql: ${TABLE}.advance_user_type ;;
    description: "Type of the advance usage. Accepted values are : no advances, repeat (when multiple advances), one-time (got advance only once)"
  }

  dimension: preferred_withdrawal_method {
    type: string
    sql: ${TABLE}.preferred_withdrawal_method ;;
    description: "The preferred method of withdrawal. Only for contractors"
  }

  dimension: preferred_withdrawal_currency {
    type: string
    sql: ${TABLE}.preferred_withdrawal_currency ;;
    description: "The currency of the preferred withdrawal. Only for contractors"
  }

  dimension: total_contractor_uploaded_files {
    type: number
    sql: ${TABLE}.total_contractor_uploaded_files ;;
    description: "Total number of uploaded files per contractor. Only for contractors"
  }

  dimension: user_source_type {
    type: string
    sql: ${TABLE}.user_source_type ;;
    description: "Source of the user. Currently the source might be : referral and firstbase"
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
    description: "If the organization has Deel HR active or not"
  }

  dimension: is_global_payroll_enabled {
    type: yesno
    sql: ${TABLE}.is_global_payroll_enabled ;;
    description: "If the organization has Global Payroll active or not"
  }

  dimension: is_eligible_for_advance {
    type: yesno
    sql: ${TABLE}.is_eligible_for_advance ;;
    description: "True if contractor is eligible for deel advance"
  }

  dimension: profile_current_admin_tags {
    type: string
    sql: ${TABLE}.profile_current_admin_tags ;;
    description: "Array with all current tags the profile has in admin"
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

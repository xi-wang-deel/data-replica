access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: dim_profile {
  sql_table_name:
    -- if dev -- dev_analytics.core.dim_profile
    -- if prod -- analytics.core.dim_profile
    ;;

  dimension: age {
    type: number
    hidden: yes
    sql: ${TABLE}."AGE";;
  }

  dimension: users_id {
    type: number
    sql: ${TABLE}."USER_ID";;
  }

  dimension: profile_uuid {
    type: string
    sql: ${TABLE}."PROFILE_UUID";;
  }

  dimension: age_bracket {
    type: string
    sql: ${TABLE}."AGE_BRACKET";;
  }

  dimension: age_bracket_year {
    type: string
    sql: ${TABLE}."AGE_BRACKET_YEAR";;
  }

  dimension: advance_user_type {
    type: string
    sql: ${TABLE}."ADVANCE_USER_TYPE" ;;
    description: "One-time, repeat, or no advances."
    group_label: "Contractor dimensions"
  }

  dimension: is_contractor_blocked {
    type: yesno
    sql: ${TABLE}."IS_CONTRACTOR_BLOCKED" ;;
    group_label: "Contractor dimensions"
  }

  dimension_group: birth {
    required_access_grants: [can_access_pii_data]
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
    sql: ${TABLE}."BIRTH_DATE" ;;
    group_label: "Personal information"
  }

  dimension: card_user_id {
    type: number
    sql: ${TABLE}."CARD_USER_ID" ;;
    group_label: "Contractor dimensions"
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
    group_label: "Personal information"
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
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

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: domain_type {
    type: string
    sql: ${TABLE}."DOMAIN_TYPE" ;;
  }

  dimension: email {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."EMAIL";;
    group_label: "Personal information"
  }

  dimension: first_name {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
    group_label: "Personal information"
  }

  dimension: first_name_english_characters {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}.first_name_english_characters ;;
    group_label: "Personal information"
    description: "First name with non-English characters translated to English characters"
  }

  dimension: middle_name {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."MIDDLE_NAME" ;;
    group_label: "Personal information"
    description: "Middle name of a worker"
  }

  dimension: gender {
    type: string
    sql: null ;;
    group_label: "Personal information"
  }

  dimension_group: got_deel_card {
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
    sql: CAST(${TABLE}."GOT_DEEL_CARD_AT" AS TIMESTAMP_NTZ) ;;
    group_label: "Contractor dimensions"
  }

  dimension: is_churn {
    type: yesno
    sql: ${TABLE}."IS_CHURN" ;;
    group_label: "Client dimensions"
  }

  dimension: is_deel_card_user {
    type: yesno
    sql: ${TABLE}."IS_DEEL_CARD_USER" ;;
    description: "Does the profile have a Deel card"
    group_label: "Contractor dimensions"
  }

  dimension: is_active_card {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_DEEL_CARD" ;;
    description: "Does the profile have a Deel card and have at least one active Deel card"
    group_label: "Contractor dimensions"
  }

  dimension: is_active_card_user {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE_DEEL_CARD_USER" ;;
    description: "Does the profile have a Deel card, have at least one active Deel card, and at least one card transaction is approved"
    group_label: "Contractor dimensions"
  }

  dimension: is_employee {
    type: yesno
    sql: ${TABLE}."IS_EMPLOYEE" ;;
  }

  dimension: is_first_profile_with_domain {
    type: yesno
    sql: ${TABLE}."IS_FIRST_PROFILE_WITH_DOMAIN" ;;
    group_label: "Client dimensions"
  }

  dimension: is_opportunity_with_that_domain {
    type: yesno
    sql: ${TABLE}."IS_OPPORTUNITY_WITH_THAT_DOMAIN" ;;
    group_label: "Client dimensions"
  }

  dimension: is_self_signup {
    type: yesno
    sql: ${TABLE}."IS_SELF_SIGNUP" ;;
    group_label: "Client dimensions"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: kyc {
    type: string
    sql: ${TABLE}."KYC" ;;
  }

  dimension: last_name {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
    group_label: "Personal information"
  }

  dimension: last_name_english_characters {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}.last_name_english_characters ;;
    group_label: "Personal information"
    description: "Last name with non-English characters translated to English characters"
  }

  dimension: last_organization_id {
    type: string
    sql: ${TABLE}."LAST_ORGANIZATION_ID" ;;
    group_label: "Client dimensions"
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
    sql: ${TABLE}."LAST_PAID_INVOICE" ;;
    group_label: "Client dimensions"
  }

  dimension_group: last_contractor_invoice_paid {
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
    sql: ${TABLE}.last_contractor_invoice_paid_at ;;
    description: "Max date of last paid invoice for contractor"
  }

  dimension: last_sf_contact_id {
    type: string
    sql: ${TABLE}."LAST_SF_CONTACT_ID" ;;
    group_label: "Client dimensions"
  }

  dimension: legal_company_name {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME" ;;
  }

  dimension: company_country {
    type: string
    sql: ${TABLE}."COMPANY_COUNTRY" ;;
  }

  dimension: company_province {
    type: string
    sql: ${TABLE}."COMPANY_PROVINCE" ;;
  }

  dimension: company_city {
    type: string
    sql: ${TABLE}."COMPANY_CITY" ;;
  }

  dimension: company_zip {
    type: string
    sql: ${TABLE}."COMPANY_ZIP" ;;
  }

  dimension: company_street {
    type: string
    sql: ${TABLE}."COMPANY_STREET" ;;
  }

  dimension: company_timezone {
    type: string
    sql: ${TABLE}."COMPANY_TIMEZONE" ;;
  }

  dimension: company_type {
    type: string
    sql: ${TABLE}."COMPANY_TYPE" ;;
  }

  dimension: is_auto_withdraw_enabled {
    type: yesno
    sql: ${TABLE}."IS_AUTO_WITHDRAW_ENABLED" ;;
    description: "When true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds"
  }

  dimension: earned_wage_access_status {
    type: string
    sql: ${TABLE}.earned_wage_access_status ;;
    description: "The status of the worker
    ACCESS_GRANTED : an org/entity admin has granted access to the worker, but the worker hasn't activated their access
    ACTIVE: the worker has activated EWA, after previously granted access by the org admin
    INACTIVE: the worker has disabled EWA"
  }

  dimension: has_accepted_get_hired_program {
    type: yesno
    sql: ${TABLE}."HAS_ACCEPTED_GET_HIRED_PROGRAM" ;;
  }

  dimension: name {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."NAME" ;;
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
    sql: ${TABLE}."LAST_LOGIN" ;;
  }

  dimension: org_status {
    type: string
    sql: ${TABLE}."ORG_STATUS" ;;
    group_label: "Client dimensions"
  }

  dimension: phone_number {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
    group_label: "Personal information"
  }

  dimension: preferred_withdrawal_currency {
    type: string
    sql: ${TABLE}."PREFERRED_WITHDRAWAL_CURRENCY" ;;
    description: "Default withdrawal currency selected by contractor in the platform"
    group_label: "Contractor dimensions"
  }

  dimension: preferred_withdrawal_method {
    type: string
    sql: ${TABLE}."PREFERRED_WITHDRAWAL_METHOD" ;;
    description: "Default withdrawal method selected by contractor in the platform"
    group_label: "Contractor dimensions"
  }

  dimension_group: profile_blocked {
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
    sql: ${TABLE}."PROFILE_BLOCKED_AT" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
    primary_key: yes
  }

  dimension: profile_type {
    type: string
    sql: case when ${TABLE}."PROFILE_TYPE" = 'contractor' and ${TABLE}."IS_EMPLOYEE" = true then 'eor_employee' else ${TABLE}."PROFILE_TYPE" end ;;
  }

  dimension: profile_category {
    type: string
    sql: ${TABLE}."PROFILE_CATEGORY" ;;
    description: "Categorizes profile as client, worker, or other based on profile type"
  }

  dimension: province_or_state {
    type: string
    map_layer_name: us_states
    sql: ${TABLE}."RESIDENTIAL_PROVINCE" ;;
    group_label: "Personal information"
  }

  dimension: residential_country {
    type: string
    sql: ${TABLE}."RESIDENTIAL_COUNTRY" ;;
    map_layer_name: countries
    group_label: "Personal information"
  }

  dimension: citizen_country {
    type: string
    sql: ${TABLE}."CITIZEN_COUNTRY" ;;
    group_label: "Personal information"
  }

  dimension: residential_province {
    type: string
    sql: ${TABLE}."RESIDENTIAL_PROVINCE" ;;
    group_label: "Personal information"
  }

  dimension: citizenship_country {
    type: string
    sql: ${TABLE}."COMPANY_PERSONAL_CITIZEN" ;;
    group_label: "Personal information"
  }

  dimension: residential_province_name {
    type: string
    sql: case
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ON' then 'Ontario'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'QC' then 'Quebec'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NS' then 'Nova Scotia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NB' then 'New Brunswick'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MB' then 'Manitoba'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'BC' then 'British Columbia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'PE' then 'Prince Edward Island'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'SK' then 'Saskatchewan'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AB' then 'Alberta'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NL' then 'Newfoundland and Labrador'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AL' then 'Alabama'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AK' then 'Alaska'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AZ' then 'Arizona'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'AR' then 'Arkansas'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'CA' then 'California'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'CO' then 'Colorado'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'CT' then 'Connecticut'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'DE' then 'Delaware'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'DC' then 'District of Columbia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'FL' then 'Florida'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'GA' then 'Georgia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'HI' then 'Hawaii'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ID' then 'Idaho'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'IL' then 'Illinois'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'IN' then 'Indiana'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'IA' then 'Iowa'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'KS' then 'Kansas'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'KY' then 'Kentucky'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'LA' then 'Louisiana'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ME' then 'Maine'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MT' then 'Montana'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NE' then 'Nebraska'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NV' then 'Nevada'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NH' then 'New Hampshire'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NJ' then 'New Jersey'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NM' then 'New Mexico'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NY' then 'New York'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'NC' then 'North Carolina'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'ND' then 'North Dakota'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'OH' then 'Ohio'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'OK' then 'Oklahoma'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'OR' then 'Oregon'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MD' then 'Maryland'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MA' then 'Massachusetts'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MI' then 'Michigan'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MN' then 'Minnesota'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MS' then 'Mississippi'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'MO' then 'Missouri'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'PA' then 'Pennsylvania'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'RI' then 'Rhode Island'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'SC' then 'South Carolina'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'SD' then 'South Dakota'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'TN' then 'Tennessee'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'TX' then 'Texas'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'UT' then 'Utah'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'VT' then 'Vermont'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'VA' then 'Virginia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WA' then 'Washington'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WV' then 'West Virginia'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WI' then 'Wisconsin'
      when ${TABLE}."RESIDENTIAL_PROVINCE" = 'WY' then 'Wyoming'
      else ${TABLE}."RESIDENTIAL_PROVINCE"
      end
      ;;
    group_label: "Personal information"
  }

  dimension: street {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."STREET" ;;
    group_label: "Personal information"
  }

  dimension: team_status {
    type: string
    sql: ${TABLE}."TEAM_STATUS" ;;
    group_label: "Client dimensions"
  }

  dimension: total_advances {
    type: number
    sql: ${TABLE}."TOTAL_ADVANCES" ;;
    group_label: "Contractor dimensions"
  }

  dimension: total_contractor_uploaded_files {
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTOR_UPLOADED_FILES" ;;
    group_label: "Contractor dimensions"
  }

  dimension: zip {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: case
          when ${residential_country} = 'CA' then
            insert(replace(replace(upper(${TABLE}."ZIP"), ' ', ''), 'AB,', ''), 4, 0, ' ')
          else ${TABLE}."ZIP"
        end ;;
    group_label: "Personal information"
  }

  dimension: is_compliance_review_confirmed {
    type: string
    sql: ${TABLE}."IS_COMPLIANCE_REVIEW_CONFIRMED" ;;
    group_label: "Client dimensions"
  }

  dimension: first_time_invoice_review_status {
    type: string
    sql: ${TABLE}."FIRST_TIME_INVOICE_REVIEW_STATUS" ;;
    group_label: "Client dimensions"
  }

  dimension: user_source_type {
    type: string
    sql: ${TABLE}."USER_SOURCE_TYPE" ;;
  }

  dimension: tax_residence_country {
    type: string
    sql: ${TABLE}."TAX_RESIDENCE_COUNTRY" ;;
  }

  dimension: invoicing_country {
    type: string
    description: "Country of the address that appears in the user's invoices"
    sql: ${TABLE}."INVOICING_COUNTRY" ;;
  }

  dimension: is_hris_beta_flag {
    type: yesno
    sql: ${TABLE}."IS_HRIS_BETA_FLAG" ;;
  }

  dimension: is_unsubscribed {
    type: yesno
    description: "Flags (yes/no) if a given email unsubscribed from one of platforms (sendgrid/outreach/hubspot)"
    sql: ${TABLE}."IS_UNSUBSCRIBED" ;;
  }

  dimension: employee_has_contractor_profile {
    type: yesno
    description: "If the employee has a contract profile as well"
    sql: ${TABLE}."EMPLOYEE_HAS_CONTRACTOR_PROFILE" ;;
  }

  dimension: is_eligible_for_advance {
    type: yesno
    description: "If contractor is eligible for deel advance"
    sql: ${TABLE}."IS_ELIGIBLE_FOR_ADVANCE" ;;
  }

  dimension: is_expense_card_enabled {
    type: yesno
    description: "This boolean indicates if an expense card is enabled for that profile"
    sql: ${TABLE}.is_expense_card_enabled ;;
  }

  dimension: profile_current_admin_tags {
    type: string
    sql: ${TABLE}."PROFILE_CURRENT_ADMIN_TAGS"::text ;;
    description: "List of tags associated to a profile in admin"
  }

  dimension: days_from_dispute_to_cdd1_approval {
    type: number
    sql: ${TABLE}."DAYS_FROM_DISPUTE_TO_CDD1_APPROVAL" ;;
    group_label: "Client dimensions"
  }

  dimension: poc_type {
    type: string
    description: "The type of POC, e.g. HR, main, financial. There can be multiple POCs per each type for an organization (depending on the size of the organization)."
    group_label: "Personal information"
    sql: ${TABLE}."POC_TYPE" ;;
  }

  dimension: poc_notes {
    type: string
    description: "Optional notes for the POC."
    group_label: "Personal information"
    sql: ${TABLE}."POC_NOTES" ;;
  }

  dimension: poc_level {
    type: string
    description: "Seniority level."
    group_label: "Personal information"
    sql: ${TABLE}."POC_LEVEL" ;;
  }

  dimension: poc_products_list {
    type: string
    description: "A string list of tagged products assigned to the profile separated by comma."
    group_label: "Personal information"
    sql: ${TABLE}."POC_PRODUCTS_LIST" ;;
  }

  dimension_group: cdd1_approval_date {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CDD1_APPROVAL_DATE" ;;
    group_label: "Client dimensions"
  }

  dimension_group: first_client_invoice {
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
    sql: ${TABLE}."FIRST_CLIENT_INVOICE_AT" ;;
  }

  dimension_group: last_email_login {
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
    sql: ${TABLE}."LAST_EMAIL_LOGIN_AT" ;;
  }

  dimension_group: email_onboarded {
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
    sql: ${TABLE}."EMAIL_ONBOARDED_AT" ;;
  }

  dimension: count_ic_mass_work_uploads {
    type: number
    sql: ${TABLE}.count_ic_mass_work_uploads ;;
    description: "Number of csv uploads made by the client for mass work statement upload feature for work submissions (hourly report)"
    group_label: "Client dimensions"
  }

  dimension: count_ic_mass_work_uploads_with_errors {
    type: number
    sql: ${TABLE}.count_ic_mass_work_uploads_with_errors ;;
    description: "Number of csv uploads that returned errors after upload that is made by the client for mass work statement upload feature for work submissions  (hourly report)"
    group_label: "Client dimensions"
  }



  ######################
  # CUSTOM DIMENSIONS
  ######################

  dimension: phone_number_no_code {
    type: string
    group_label: "EOR Insurer fields"
    sql: right(${phone_number}, 10) ;;
  }

  dimension: age_brackets {
    type: string
    sql:
      case
        when ${age} between 16 and 24 then '16 - 24'
        when ${age} between 25 and 34 then '25 - 34'
        when ${age} between 35 and 44 then '35 - 44'
        when ${age} between 45 and 54 then '45 - 54'
        when ${age} between 55 and 64 then '55 - 64'
        when ${age} between 65 and 80 then '65 - 80'
      end;;
    group_label: "Personal information"
  }

  # dd-mm-yyyy for MX providers

  dimension: birth_date_dd_mm_yyyy {
    required_access_grants: [can_access_pii_data]
    group_label: "EOR Insurer fields"
    type: string
    sql: concat(split_part(${birth_date}, '-', 3), '-', split_part(${birth_date}, '-', 2), '-', split_part(${birth_date}, '-', 1));;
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
    sql: CAST(${TABLE}."ARCHIVED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: has_logged_in {
    type: yesno
    description: "Boolean flag for if a Profile has logged in through their Deel profile"
    sql: coalesce(${last_login_date} is not null, false) ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      profile_id,
      name,
      email,
      legal_company_name
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
  }

  measure: EOR_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    filters: [profile_type: "eor_employee"]
  }

  measure: count_eligible_contractors_for_advance {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    filters: [is_eligible_for_advance: "yes"]
    description: "The number of contractors eligible for deel advance"
  }


  measure: sum_ic_mass_work_uploads {
    type: sum
    sql: ${count_ic_mass_work_uploads} ;;
    drill_fields: [detail*]
    description: "The sum of all mass csv work uploads for contractors"
  }

  measure: sum_ic_mass_work_uploads_with_errors {
    type: sum
    sql: ${count_ic_mass_work_uploads_with_errors} ;;
    drill_fields: [detail*]
    description: "The sum of all mass csv work uploads for contractors that has errors"
  }

  measure: contractor_profiles {
    type: count_distinct
    sql: case when ${profile_type} = 'contractor' and ${is_employee} = false then ${profile_id} end ;;
    drill_fields: [detail*]
  }

  measure: employee_profiles_with_contractor_profiles {
    type: count_distinct
    sql: case when ${employee_has_contractor_profile} = true and ${is_employee} = true then ${profile_id} end ;;
    drill_fields: [detail*]
  }

  measure: eor_and_contractor_profiles_on_total_employee_profiles{
    type: number
    value_format: "0.00%"
    sql:  ${employee_profiles_with_contractor_profiles}/nullif(${EOR_profiles},0);;
    drill_fields: [detail*]
  }

  measure: eor_and_contractor_profiles_on_total_contractor_profiles{
    type: number
    value_format: "0.00%"
    sql:  ${employee_profiles_with_contractor_profiles}/nullif(${contractor_profiles},0);;
    drill_fields: [detail*]
  }

  measure: avg_days_from_dispute_to_cdd1_approval {
    type: average
    value_format: "0.00"
    sql:  ${days_from_dispute_to_cdd1_approval} ;;
    drill_fields: [detail*]
  }
}

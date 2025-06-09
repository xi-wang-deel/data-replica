access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: dim_gp_employments {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.dim_gp_employments
    -- if prod -- analytics.payroll.dim_gp_employments
    ;;

  dimension: admin_link_to_contract {
    type: string
    sql: ${TABLE}."ADMIN_LINK_TO_CONTRACT" ;;
    link: {
      label: "Admin link to contract"
      url: "{{ admin_link_to_contract }}"
    }
  }

  dimension: people_list_status {
    type: string
    sql: ${TABLE}."PEOPLE_LIST_STATUS" ;;
  }

  dimension: registration_lead_time {
    type: string
    sql: ${TABLE}."REGISTRATION_LEAD_TIME" ;;
  }

  dimension: is_registered_by_icp {
    type: yesno
    sql: ${TABLE}."IS_REGISTERED_BY_ICP" ;;
  }

  dimension_group: onboarding_due_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ONBOARDING_DUE_DATE" ;;
  }

  dimension_group: onboarding_completed_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ONBOARDING_COMPLETED_AT" ;;
  }

  dimension: client_team_id {
    type: number
    sql: ${TABLE}."CLIENT_TEAM_ID" ;;
  }

  dimension: contractor_profile_id {
    type: string
    description: "Employee`s profile ID"
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: contract_oid {
    type: string
    primary_key: yes
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension_group: contract_created_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CONTRACT_CREATED_AT" ;;
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }

  dimension: employment_id {
    type: string
    sql: ${TABLE}."EMPLOYMENT_ID" ;;
  }

  dimension: employee_number {
    type: string
    sql: ${TABLE}."EMPLOYEE_NUMBER" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: employment_state {
    type: string
    sql: ${TABLE}."EMPLOYMENT_STATE" ;;
  }

  dimension: integration_type {
    type: string
    sql: ${TABLE}."INTEGRATION_TYPE" ;;
  }

  dimension: onboarding_method {
    type: string
    sql: ${TABLE}."ONBOARDING_METHOD" ;;
  }

   dimension: is_profiles_first_gp_contract {
    type: yesno
    description: "Indicates whether this GP employment is the first for the Profile. Will aid as filter for Employee onboarding timestamps"
    sql: ${TABLE}."IS_PROFILES_FIRST_GP_CONTRACT" ;;
  }

  dimension: has_employee_profile_logged_in {
    type: yesno
    sql: ${TABLE}."HAS_EMPLOYEE_PROFILE_LOGGED_IN" ;;
  }

  dimension: was_created_via_integration {
    type: yesno
    sql: ${TABLE}."WAS_CREATED_VIA_INTEGRATION" ;;
  }

  dimension: was_created_via_mass_upload {
    type: yesno
    sql: ${TABLE}."WAS_CREATED_VIA_MASS_UPLOAD" ;;
  }

  dimension: gp_contract_id {
    type: number
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }

  dimension: is_migrated_from_previous_payroll_provider {
    type: yesno
    sql: ${TABLE}."IS_MIGRATED_FROM_PREVIOUS_PAYROLL_PROVIDER" ;;
  }

  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }

  dimension_group: last_login_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_LOGIN_AT" ;;
  }

  dimension_group: user_created_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."USER_CREATED_AT" ;;
  }

  dimension_group: compliance_docs_completed_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."COMPLIANCE_DOCS_COMPLETED_AT" ;;
  }

  dimension_group: additional_details_completed_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ADDITIONAL_DETAILS_COMPLETED_AT" ;;
  }

  dimension_group: bank_details_completed_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."BANK_DETAILS_COMPLETED_AT" ;;
  }

  dimension_group: leaver_cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LEAVER_CYCLE_START_DATE" ;;
  }

  dimension: name {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: payroll_settings_name {
    type: string
    description: "Name of the payroll settings. It is the same as the name of payroll group"
    sql: ${TABLE}.payroll_settings_name ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: payroll_settings_id {
    type: string
    description: "Payroll settings (pay group) identification"
    sql: ${TABLE}.payroll_settings_id ;;
  }

  dimension: gp_onboarding_emails {
    type: string
    sql: ${TABLE}."GP_ONBOARDING_EMAILS" ;;
  }

  dimension: is_onboarded {
    type: yesno
    sql: coalesce(${contract_status} in ('in_progress', 'completed', 'scheduled', 'onboarded'), false) ;;
  }

  dimension: is_late_onboarding {
    type: yesno
    sql: coalesce(coalesce(${onboarding_completed_at_date},current_date()) > ${onboarding_due_date_date}, false) as is_late ;;
  }

  dimension: hours_to_onboard {
    type: number
    description: "Hours from contract creation date to onboarding completed at timestamp."
    sql: ${TABLE}."HOURS_TO_ONBOARD" ;;
  }

  dimension: days_to_onboard {
    type: number
    description: "Hours to onboard divided by 24"
    sql: round(${hours_to_onboard} / 24, 2);;
  }

  dimension: is_at_risk_missing_onboarding {
    type: yesno
    sql:
      case
        when ${onboarding_completed_at_date} is null and datediff(day, ${onboarding_due_date_date}, current_date()) between 0 and 7 then true
        else false
      end;;
  }

  dimension_group: starter_cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."STARTER_CYCLE_START_DATE" ;;
  }

  dimension_group: completion_date {
    type: time
    description: "End date of GP employee's contract"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."COMPLETION_DATE" ;;
  }

  dimension_group: employment_payroll_settings_effective_date {
    type: time
    label: "Employment Payroll Settings Effective"
    description: "Date past which the payroll settings association came into effect"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.employment_payroll_settings_effective_date ;;
  }

  dimension: is_employee_entity_transfer {
    type: yesno
    description: "Employees who have moved within entities in the same org"
    sql: ${TABLE}.is_employee_entity_transfer ;;
  }

  dimension: creator_profile_id {
    type: string
    description: "Profile ID of who create the contract"
    sql: ${TABLE}.creator_profile_id ;;
  }

  dimension: is_creator_deel_employee {
    type: yesno
    description: "Boolean flag was creator deel employee or not"
    sql: ${TABLE}.is_creator_deel_employee ;;
  }

  dimension: creator_email {
    type: string
    description: "Email of the person who created the contract"
    sql: ${TABLE}.creator_email ;;
  }

  dimension: creator_name {
    type: string
    description: "Name of the person who created the contract"
    sql: ${TABLE}.creator_name ;;
  }

  dimension: first_cycle_start_date {
    type: date
    description: "Start date of the employment's first payroll cycle"
    sql: ${TABLE}.first_cycle_start_date ;;
  }

  dimension: last_cycle_start_date {
    type: date
    description: "End date of the employment's first payroll cycle"
    sql: ${TABLE}.last_cycle_start_date ;;
  }

  dimension: first_regular_cycle_start_date {
    type: date
    description: "The payroll cycle start date for the contract's first regular cycle"
    sql: ${TABLE}.first_regular_cycle_start_date ;;
  }


#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: has_bank_details {
    type: yesno
    sql: case when ${bank_details_completed_at_date} is not null then true else false end ;;
    description: "Boolean for if Bank Details have been completed for this employee"
  }

  dimension: has_additional_details {
    type: yesno
    sql: case when ${additional_details_completed_at_date} is not null then true else false end ;;
    description: "Boolean for if Additional Details have been completed for this employee"
  }

  dimension: has_compliance_docs {
    type: yesno
    sql: case when ${compliance_docs_completed_at_date} is not null then true else false end ;;
    description: "Boolean for if compliance documents have been completed for this employee"
  }

  dimension: has_onboarding_email_sent {
    type: yesno
    sql: case when ${TABLE}.gp_onboarding_emails::string like '%GP_EMPLOYEE_ACTIVATE_ACCOUNT%' = true then true else false end ;;
    description: "Boolean to indicate whether the onboarding invitation email has been sent for an employee. "
  }

#########################
#--------MEASURE--------#
#########################

  measure: count {
    type: count
    hidden: yes
  }

#########################
#---------SETS---------#
#########################

  set: employment_drill_fields {
    fields: [dim_gp_entities.legal_entity_name, dim_gp_entities.country_code, name, contract_status, is_onboarded, onboarding_due_date_date, onboarding_completed_at_date, admin_link_to_contract]
  }





parameter: date_granularity_param {
  type: unquoted
  allowed_value: {value: "Daily"}
  allowed_value: {value: "Weekly"}
  allowed_value: {value: "Monthly"}
  allowed_value: {value: "Quarterly"}
  allowed_value: {value: "Yearly"}
}

dimension: dynamic_date_field{
  label: "{%
  if date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Quarterly' %}Quarters{%
  elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Yearly' %}Years{%
  elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Monthly' %}Months{%
  elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Weekly' %}Weeks{%
  elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Daily' %}Days{%
  else %}Dynamic Date Field{%
  endif %}"
  group_label: "Dynamic Fields"
  description: "Date field that can be set to a specified aggregate level via parameter selection."
  sql:
    {% if date_granularity_param._parameter_value == 'Daily' %}
      ${contract_created_at_date}
    {% elsif date_granularity_param._parameter_value == 'Weekly' %}
      ${contract_created_at_week}
    {% elsif date_granularity_param._parameter_value == 'Monthly' %}
      ${contract_created_at_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${contract_created_at_quarter}
    {% elsif date_granularity_param._parameter_value == 'Yearly' %}
      ${contract_created_at_year}
    {% else %}
      ${contract_created_at_date}
    {% endif %} ;;
}
}

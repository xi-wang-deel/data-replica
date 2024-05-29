view: fact_signup_and_onboarding_organizations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_signup_and_onboarding_organizations
    -- if prod -- analytics.dbt_product.fact_signup_and_onboarding_organizations
    ;;

  dimension: organization_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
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
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: minutes_in_onboarding {
    type: number
    sql: ${TABLE}."MINUTES_IN_ONBOARDING" ;;
  }

  dimension_group: signup_completed_datetime {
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
    sql: CAST(${TABLE}."SIGNUP_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: onboarding_completed_datetime {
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
    sql: CAST(${TABLE}."ONBOARDING_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_paid_invoice_at {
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
    sql: CAST(${TABLE}."FIRST_PAID_INVOICE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: activated_30days_after_onboarding {
    type: string
    sql: ${TABLE}."ACTIVATED_30DAYS_AFTER_ONBOARDING" ;;
  }

  dimension: activated_60days_after_onboarding {
    type: string
    sql: ${TABLE}."ACTIVATED_60DAYS_AFTER_ONBOARDING" ;;
  }

  dimension: completed_signup_no_onboarding_started {
    type: yesno
    sql: ${TABLE}."COMPLETED_SIGNUP_NO_ONBOARDING_STARTED" ;;
  }





##### Signup & Onboarding steps #####

##### Timestamps

  dimension_group: user_registered_step_datetime {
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
    sql: CAST(${TABLE}."USER_REGISTERED_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: user_verified_step_datetime {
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
    sql: CAST(${TABLE}."USER_VERIFIED_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_team_created_step_datetime {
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
    sql: CAST(${TABLE}."FIRST_TEAM_CREATED_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: profile_completed_step_datetime {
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
    sql: CAST(${TABLE}."PROFILE_COMPLETED_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: provide_your_company_details_step_datetime {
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
    sql: CAST(${TABLE}."PROVIDE_YOUR_COMPANY_DETAILS_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: create_a_contract_step_datetime {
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
    sql: CAST(${TABLE}."CREATE_A_CONTRACT_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: set_up_a_payment_method_step_datetime {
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
    sql: CAST(${TABLE}."SET_UP_A_PAYMENT_METHOD_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: onboarding_completed_step_datetime {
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
    sql: CAST(${TABLE}."ONBOARDING_COMPLETED_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: link_services_step {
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
    sql: CAST(${TABLE}."LINK_SERVICES_STEP_DATETIME" AS TIMESTAMP_NTZ) ;;
    description: "time when the organization completed the link your services step"
  }


##### If the step was completed or not

  dimension: is_user_registered {
    type: yesno
    sql: ${TABLE}."IS_USER_REGISTERED" ;;
  }

  dimension: is_user_verified {
    type: yesno
    sql: ${TABLE}."IS_USER_VERIFIED" ;;
  }

  dimension: is_first_team_created {
    type: yesno
    sql: ${TABLE}."IS_FIRST_TEAM_CREATED" ;;
  }

  dimension: is_profile_completed {
    type: yesno
    sql: ${TABLE}."IS_PROFILE_COMPLETED" ;;
  }

  dimension: are_company_details_provided {
    type: yesno
    sql: ${TABLE}."ARE_COMPANY_DETAILS_PROVIDED" ;;
  }

  dimension: is_first_contract_created {
    type: yesno
    sql: ${TABLE}."IS_FIRST_CONTRACT_CREATED" ;;
  }

  dimension: is_payment_method_set_up {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_METHOD_SET_UP" ;;
  }

  dimension: is_onboarding_completed {
    type: yesno
    sql: ${TABLE}."IS_ONBOARDING_COMPLETED" ;;
  }

  dimension: all_onboarding_steps_completed {
    type: yesno
    sql: ${TABLE}."ALL_ONBOARDING_STEPS_COMPLETED" ;;
  }

  dimension: has_services_linked {
    type: yesno
    sql: coalesce(${link_services_step_date} is not null, false) ;;
    description: "Boolean for has the organization completed the link your services (integration) step"
  }

##### METRICS ######

##### GENERAL Metrics #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: []
  }



##### SIGNUP Metrics #####

## Base Metrics

  measure: count_signup_completions {
    label: "Count Signup completions"
    type: count_distinct
    sql:  case when ${signup_completed_datetime_date} is not null then ${organization_id} end ;;
  }

  measure: count_signup_completions_30day_after_creation {
    label: "Count Signup Completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_signup_completions_60day_after_creation {
    label: "Count Signup Completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${signup_completed_datetime_raw}) <= 86400 then ${organization_id} end ;;
  }


## Ratio Metrics

  measure: total_signedup__out_of_total_created {
    label: "Total Signed-up over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions} / nullif(${total_organizations},0);;
  }

  measure: total_signedup_30days_out_total_created {
    label: "Total Signed up in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_signedup_60days_out_total_created {
    label: "Total Signed up in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_signup_completions_60day_after_creation} / nullif(${total_organizations},0);;
  }


##### ONBOARDING METRICS #####


## Base Metrics

  measure: count_onboarding_completions {
    label: "Count Onboarding completions"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null then ${organization_id} end ;;
  }

  measure: onboarded_in_30_days_avg_days {
    label: "Onboarded in 30 days - AVG Onboarding Days"
    type: average
    value_format: "0.0"
    sql:  (case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${minutes_in_onboarding} end)/1440 ;;
  }

  measure: AVG_days_in_onboarding {
    type: average
    value_format: "0.00"
    sql: ${minutes_in_onboarding}/1440 ;;
  }

  measure: onboarded_in_30_days {
    label: "Onboarded in 30 days"
    type: count_distinct
    sql:  case when ${onboarding_completed_datetime_date} is not null and ${minutes_in_onboarding} <=43200 then ${organization_id} end ;;
  }

  measure: count_onboarded_completions_30day_after_creation {
    label: "Count Onboarding completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_onboarded_completions_60day_after_creation {
    label: "Count Onboarding completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) > 0 and datediff(minute,${created_at_raw},${onboarding_completed_datetime_raw}) <= 86400 then ${organization_id} end ;;
  }

  measure: count_completed_signup_not_started_onboarding{
    label: "Orgs which completed signup but not started the Onboarding"
    type: count_distinct
    sql: case when ${completed_signup_no_onboarding_started} = 'yes' then ${TABLE}."ORGANIZATION_ID" end ;;
  }


## Ratio Metrics

  measure: total_onboarded_out_of_total_created {
    label: "Total Onboarded over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${total_organizations},0);;
  }

  measure: total_onboarded_out_of_total_signed_up {
    label: "Total Onboarded over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${count_signup_completions},0);;
  }

  measure: onboarded_in_30_days_out_total_signed_up {
    label: "Onboarded in 30 days over Total Signed up"
    type: number
    value_format_name: percent_0
    sql:  ${onboarded_in_30_days} / nullif(${count_signup_completions},0);;
  }

  measure: Signup_completed_not_started_onboarding__out_of_total_signup_completions {
    label: "Orgs which completed signup but not started the Onboarding over Total Signup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_completed_signup_not_started_onboarding} / nullif(${count_signup_completions},0);;
  }

  measure: Onboarding_completed__out_of_total_signup_completions {
    label: "Completed Onboarding over Total Signup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarding_completions} / nullif(${count_signup_completions},0);;
  }

  measure: onboarded_in_30_days_out_total_signed_up_completions {
    label: "Onboarded in 30 days over Total Signedup Completions"
    type: number
    value_format_name: percent_0
    sql:  ${onboarded_in_30_days} / nullif(${count_signup_completions},0);;
  }

  measure: total_onboarded_30days_out_total_created {
    label: "Total Onboarded in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarded_completions_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_onboarded_60days_out_total_created {
    label: "Total Onboarded in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_onboarded_completions_60day_after_creation} / nullif(${total_organizations},0);;
  }


##### ACTIVATION Metrics #####

## Base Metrics

  measure: count_activation_completions {
    label: "Count Activation Completions"
    type: count_distinct
    sql:  case when ${first_paid_invoice_at_date} is not null then ${organization_id} end ;;
  }

  measure: count_activated_30days_after_onboarding {
    label: "Count Activated in 30 days after Onboarding"
    type: count_distinct
    sql:  case when ${activated_30days_after_onboarding} = 'yes' then ${organization_id} end ;;
  }

  measure: count_activated_60days_after_onboarding {
    label: "Count Activated in 60 days after Onboarding"
    type: count_distinct
    sql:  case when ${activated_60days_after_onboarding} = 'yes' then ${organization_id} end ;;
  }

  measure: count_activated_30day_after_creation {
    label: "Count Activation completions - 30 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) > 0 and datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) <= 43200 then ${organization_id} end ;;
  }

  measure: count_activated_60day_after_creation {
    label: "Count Activation completions - 60 days after Creation"
    type: count_distinct
    sql:  case when datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) > 0 and datediff(minute,${created_at_raw},${first_paid_invoice_at_raw}) <= 86400 then ${organization_id} end ;;
  }


## Ratio Metrics

  measure: total_activated_out_of_total_created {
    label: "Total Activated over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activation_completions} / nullif(${total_organizations},0);;
  }

  measure: total_activatedd__out_total_onboarded_completions {
    label: "Total Activated over Total Onboarded Completions"
    type: number
    value_format_name: percent_0
    sql:  ${count_activation_completions} / nullif(${count_onboarding_completions},0);;
  }

  measure: total_activated_30days_out_total_created {
    label: "Total Activated in 30 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_30day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_activated_60days_out_total_created {
    label: "Total Activated in 60 days over Total Created Orgs"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_60day_after_creation} / nullif(${total_organizations},0);;
  }

  measure: total_activated_30days__out_of_total_onboarded {
    label: "Total Activated in 30 days over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_30days_after_onboarding} / nullif(${count_onboarding_completions},0);;
  }

  measure: total_activated_60days__out_of_total_onboarded {
    label: "Total Activated in 60 days over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${count_activated_60days_after_onboarding} / nullif(${count_onboarding_completions},0);;
  }

  measure: link_your_services_out_of_total_onboarded {
    label: "Ratio - Link your Services over Total Onboarded"
    type: number
    value_format_name: percent_0
    sql:  ${count_services_linked_completions} / nullif(${count_onboarding_completions},0);;
  }



###### How many orgs completed the respective steps

  measure: count_user_registered_completions {
    label: "Count User Registered Completions"
    type: count_distinct
    sql:  case when ${is_user_registered} = true then ${organization_id} end ;;
  }

  measure: count_user_verified_completions {
    label: "Count User Verified Completions"
    type: count_distinct
    sql:  case when ${is_user_verified} = true then ${organization_id} end ;;
  }

  measure: count_is_first_team_created_completions {
    label: "Count First Team Created Completions"
    type: count_distinct
    sql:  case when ${is_first_team_created} = true then ${organization_id} end ;;
  }

  measure: count_profile_completed_completions {
    label: "Count Profile (Signup) Completions"
    type: count_distinct
    sql:  case when ${is_profile_completed} = true then ${organization_id} end ;;
  }

  measure: count_are_company_details_provided_completions {
    label: "Count Company Details Provided Completions"
    type: count_distinct
    sql:  case when ${are_company_details_provided} = true then ${organization_id} end ;;
  }

  measure: count_is_first_contract_created_completions {
    label: "Count First Contract Completions"
    type: count_distinct
    sql:  case when ${is_first_contract_created} = true then ${organization_id} end ;;
  }

  measure: count_is_payment_method_set_up_completions {
    label: "Count Payment Method Completions"
    type: count_distinct
    sql:  case when ${is_payment_method_set_up} = true then ${organization_id} end ;;
  }

  measure: count_services_linked_completions {
    label: "Count Link your Services Completions"
    type: count_distinct
    sql:  case when ${has_services_linked} = true then ${organization_id} end ;;
  }


###### How many orgs DID NOT complete the respective onboarding steps

##### Metrics

  measure: count_are_company_details_provided_not_completed {
    label: "Metric - Count Company Details Provided Not Completed"
    type: count_distinct
    group_label: "Onboarding Steps - Not Completed"
    sql:  case when ${is_profile_completed} = true and ${are_company_details_provided} = false and (${is_first_contract_created} = true or ${is_payment_method_set_up} = true) then ${organization_id} end ;;
  }

  measure: count_is_first_contract_created_not_completed {
    label: "Metric - Count First Contract Not Completed"
    type: count_distinct
    group_label: "Onboarding Steps - Not Completed"
    sql:  case when ${is_profile_completed} = true and ${is_first_contract_created} = false and (${are_company_details_provided} = true or ${is_payment_method_set_up} = true) then ${organization_id} end ;;
  }

  measure: count_is_payment_method_set_up_not_completed {
    label: "Metric - Count Payment Method Not Completed"
    type: count_distinct
    group_label: "Onboarding Steps - Not Completed"
    sql:  case when ${is_profile_completed} = true and ${is_payment_method_set_up} = false and (${is_first_contract_created} = true or ${are_company_details_provided} = true) then ${organization_id} end ;;
  }


##### Ratios

  measure: company_details_provided_not_completed_out_of_total_onboarded {
    label: "Ratio - Company Detailes Provided Not completed over Total Onboarded"
    type: number
    group_label: "Onboarding Steps - Not Completed"
    value_format_name: percent_0
    sql:  ${count_are_company_details_provided_not_completed} / nullif(${count_signup_completions},0);;
  }

  measure: first_contract_not_completed_out_of_total_onboarded {
    label: "Ratio - First Contract Not Completed over Total Onboarded"
    type: number
    group_label: "Onboarding Steps - Not Completed"
    value_format_name: percent_0
    sql:  ${count_is_first_contract_created_not_completed} / nullif(${count_signup_completions},0);;
  }

  measure: payment_method_not_completed_out_of_total_onboarded {
    label: "Ratio - Payment Method Not Completed over Total Onboarded"
    type: number
    group_label: "Onboarding Steps - Not Completed"
    value_format_name: percent_0
    sql:  ${count_is_payment_method_set_up_not_completed} / nullif(${count_signup_completions},0);;
  }

}

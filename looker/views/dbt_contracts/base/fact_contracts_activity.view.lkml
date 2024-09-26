view: fact_contracts_activity {
  sql_table_name:
    -- if dev -- dev_analytics.core.fact_contracts_activity
    -- if prod -- analytics.core.fact_contracts_activity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:12/19/23;;
## Updated date:18/03/24;;
## Description:'This view is the single source of truth for activity related metrics of all contract types. This model only includes the contracts that are active each day.';;

#}

##################
#---DIMENSIONS---#
##################


#{

    dimension: unique_key {
      type: string
      group_label: "Contract fields"
      primary_key: yes
      sql: ${TABLE}.unique_key ;;
      description: "Unique key"
    }

    dimension_group: date {
      type: time
      group_label: "Contract fields"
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
      description: "Any day from 2018 until current date. Should be used to check the activity date concerned."
      sql: ${TABLE}."DATE" ;;
    }

     dimension: is_month_last_day_or_now {
      type: number
      group_label: "Contract fields"
      sql: ${TABLE}.is_month_last_day_or_now ;;
      description: "Flag to identify if the day of activity is the last day of the month or the current day"
    }


    dimension: contract_id {
      type: number
      group_label: "Contract fields"
      sql: ${TABLE}.contract_id ;;
      description: "Numerical contract ID from Deel platform"
    }

    dimension: contract_oid {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.contract_oid ;;
      description: "Contract_oid from contracts table"
    }

    dimension: team_id {
      type: number
      group_label: "Contract fields"
      sql: ${TABLE}.team_id ;;
      description: "Team ID"
    }

    dimension: hris_profile_id {
      type: number
      group_label: "Contract fields"
      sql: ${TABLE}.hris_profile_id ;;
      description: "Reference to profile on hris_profiles table"
    }

    dimension: contract_type {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.contract_type ;;
      description: "Type of contract (payg tasks, time based, etc.)"
    }

    dimension: contract_type_main {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.contract_type_main ;;
      description: "Main contract type:
      1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
      2. EOR
      3. GP
      4. HRIS
      5. PEO"
    }

    dimension: contract_type_group {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.contract_type_group ;;
      description: "Shows the type of contract. There are 3 main contract types deel has;
      1. IC
      a. Pay as you go: pay_as_you_go_time_based, payg_tasks
      b. Fixed-term contract: ongoing_time_based
      c. Milestone: payg_milestones
      2. EOR: eor
      3. Direct Employee
      a. GP: global_payroll
      b. HRIS: hris_direct_employee
      4. PEO: peo"
    }

    dimension: contract_status {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.contract_status ;;
      description: "Current contract status. One of the following values:

      | status                            | definition                                       |
      |-----------------------------------|--------------------------------------------------|
      | new                               |                                                  |
      | under_review                      |                                                  |
      | waiting_for_employee_contract     |                                                  |
      | waiting_for_client_sign           |                                                  |
      | waiting_for_contractor_sign       |                                                  |
      | waiting_for_eor_sign              |                                                  |
      | waiting_for_employee_sign         |                                                  |
      | processing_payment                |                                                  |
      | awaiting_deposit_paymen           |                                                  |
      | in_progress                       |                                                  |
      | rejected                          |                                                  |
      | waiting_for_client_payment        |                                                  |
      | user_cancelled                    |                                                  |
      | cancelled                         |                                                  |
      | completed                         |                                                  |"
    }

    dimension: admin_dash_link {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.admin_dash_link ;;
      description: "Contract admin dashboard link"
    }

    dimension: job_title_name {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.job_title_name ;;
      description: "Name of the contract's job title"
    }

    dimension: country {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.country ;;
      description: "Contract country"
    }

    dimension: state {
      type: string
      group_label: "Contract fields"
      sql: coalesce(${TABLE}.state, ${TABLE}.employment_state_final) ;;
      description: "Country state (location) of the contract"
    }

    dimension: compensation_currency {
      type: string
      group_label: "Contract fields"
      sql: ${TABLE}.compensation_currency ;;
      description: "Currency chosen by the contract in the term of employment to receive the money"
    }

    dimension: is_hourly_compensation {
      type: yesno
      group_label: "Contract fields"
      sql: ${TABLE}.is_hourly_compensation ;;
      description: "Boolean showing whether the contract compensation scale hourly"
    }

    dimension: has_background_check {
      type: yesno
      group_label: "Contract fields"
      sql: ${TABLE}.has_background_check ;;
      description: "True if the contract is associated with a background check"
    }

    dimension: is_new_contract {
      type: yesno
      group_label: "Contract fields"
      sql: ${TABLE}.is_new_contract ;;
      description: "Boolean showing whether the contract is a new contract"
    }

    dimension: is_active_on_date {
      type: yesno
      group_label: "Contract fields"
      sql: ${TABLE}.is_active_on_date ;;
      description: "Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation."
    }

    dimension: is_contract_payable_current_month {
      type: yesno
      group_label: "Contract fields"
      sql: ${TABLE}.ic_is_contract_payable_current_month ;;
      description: "Booelan flag for showing whether the contract is payable at this month.
      A contract is payable if it has any invoice issued in a given month (open, pending, processing, paid)."
    }

    dimension: has_misclassification_signal {
      type: yesno
      group_label: "Contract fields"
      sql: ${TABLE}.ic_has_misclassification_signal ;;
      description: "Boolean flag to identify if contract has a missclassification signal"
    }

    dimension: is_paid_outside_of_deel {
      type: yesno
      group_label: "Contract fields"
      sql: ${TABLE}.ic_is_paid_outside_of_deel ;;
      description: "Boolean flag to indicate that contractor is paid through external payment provider"
    }

    dimension_group: first_work_date {
      type: time
      group_label: "Contract fields"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.first_work_date ;;
      description: "Date when the employment starts. Valid for all workers"
    }

    dimension_group: completed {
      type: time
      group_label: "Contract fields"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.actual_end_date ;;
      description: "Date of (actual) contract completion"
    }

    dimension_group: activated_at {
      type: time
      group_label: "Contract fields"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.activated_at ;;
      description: "Timestamp where the contract becomes active (activation logic is different for each contract type)"
    }

    dimension_group: deactivated_at {
      type: time
      group_label: "Contract fields"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.deactivated_at ;;
      description: "Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)"
    }

    dimension: has_mobility_management_fee_subscription {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.has_mobility_management_fee_subscription ;;
      description: "Boolean flag to identify if contract has a mobility management fee subscription"
    }

    dimension: eor_has_work_visa {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.eor_has_work_visa ;;
      description: "Boolean flag to identify if an EOR contract has a work visa"
    }

    dimension: is_shielded {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.is_shielded ;;
      description: "Boolean flag to identify if contract is shielded"
    }

    dimension: has_nda_active {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.has_nda_active_on_date ;;
      description: "Shows whether there is any ndas active related to this contract"
    }

    dimension: has_dpa_active {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.has_dpa_active_on_date ;;
      description: "Shows whether there is any dpa active related to this contract"
    }

    dimension: has_hofy_active {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.has_hofy_active_on_date ;;
      description: "Shows whether there is any hofy equipment active related to this contract"
    }

    dimension: has_travel_insurance_active {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.has_travel_insurance_active_on_date ;;
      description: "Shows whether there is any travel_insurance active related to this contract"
    }

    dimension: has_wework_active {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.has_coworking_accesses_active_on_date ;;
      description: "Shows whether there is any coworking access active related to this contract"
    }

    dimension: has_provided_equipment_active {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.has_provided_equipment_active_on_date ;;
      description: "Shows whether there is any active provided equipment related to this contract"
    }

    dimension: ic_is_premium_active {
      type: yesno
      group_label: "Addon/Feature"
      sql: ${TABLE}.ic_is_premium_active_on_date ;;
      description: "Shows true if contract has premium active"
    }

    dimension: employment_country {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_employment_country ;;
      description: "Country of employment"
    }

    dimension: eor_name {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_name ;;
      description: "EOR short name - used for analytical purposes."
    }

    dimension: eor_type {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_type ;;
      description: "Type of EOR (Employer of Record)."
    }

    dimension: eor_is_internal {
      type: yesno
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_is_internal ;;
      description: "Boolean flag to identify if contract is deel internal eor contract."
    }

    dimension: eor_termination_type {
      type: string
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_termination_type ;;
      description: "EOR termination type"
    }

    dimension: is_payroll_active {
      type: yesno
      group_label: "EOR Contracts"
      sql: ${TABLE}.eor_is_payroll_active ;;
      description: "Boolean showing whether the eor contract has an active payroll"
    }

    dimension: contractor_profile_id {
      type: number
      group_label: "Contractor/Employee fields"
      sql: ${TABLE}.worker_profile_id ;;
      description: "Contractor profile ID"
    }

    dimension: contractor_email {
      type: string
      group_label: "Contractor/Employee fields"
      sql: ${TABLE}.worker_email ;;
      description: "user email address (not being used anymore)"
    }

    dimension: contractor_name {
      type: string
      group_label: "Contractor/Employee fields"
      sql: ${TABLE}.worker_name ;;
      description: "generated full name "
    }

    dimension: contractor_country {
      type: string
      group_label: "Contractor/Employee fields"
      sql: ${TABLE}.worker_country ;;
      description: "The user's country"
    }

    dimension: job_title {
      type: string
      group_label: "Contractor/Employee fields"
      sql: ${TABLE}.job_title ;;
      description: " "
    }

    dimension: job_title_group {
      type: string
      group_label: "Contractor/Employee fields"
      sql: ${TABLE}.job_title_clean_grouped ;;
      description: "Grouping of the job title family"
    }

    dimension: client_profile_id {
      type: number
      group_label: "Client fields"
      sql: ${TABLE}.client_profile_id ;;
      description: "Client profile ID"
    }

    dimension: client_email {
      type: string
      group_label: "Client fields"
      sql: ${TABLE}.client_email ;;
      description: "user email address (not being used anymore)"
    }

    dimension: client_name {
      type: string
      group_label: "Client fields"
      sql: ${TABLE}.client_name ;;
      description: "generated full name"
    }

    dimension: client_country {
      type: string
      group_label: "Client fields"
      sql: ${TABLE}.client_country ;;
      description: "The user's country "
    }

    dimension: organization_id {
      type: number
      group_label: "Organization fields"
      sql: ${TABLE}.organization_id ;;
      description: "Organization ID"
    }

    dimension: company_name {
      type: string
      group_label: "Organization fields"
      sql: ${TABLE}.company_name ;;
      description: "The name of the organization when registering on Deel platform"
    }

      dimension: hiring_country {
      type: string
      group_label: "Organization fields"
      sql: ${TABLE}.hiring_country ;;
      description: "Hiring country"
    }

    dimension: company_size_segment {
      type: string
      group_label: "Organization fields"
      sql: ${TABLE}.company_size_segment ;;
      description: ""
    }

    dimension: company_segment {
      type: string
      group_label: "Organization fields"
      sql: ${TABLE}.company_segment ;;
      description: "Company segment from salesforce "
    }

    dimension: industry {
      type: string
      group_label: "Organization fields"
      sql: ${TABLE}.industry ;;
      description: "The industry the account's company is in"
    }

    dimension: first_payment_date {
      type: date
      group_label: "Organization fields"
      sql: ${TABLE}.first_payment_date ;;
      description: "Date of the first paid invoice per organization (only consider type PAYMENT)  "
    }

    dimension_group: deel_hr_access_status_changed_at {
      type: time
      group_label: "Organization fields"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.deel_hr_access_status_changed_at ;;
      description: "When the organization most recently gained or lost access to HRIS features. Related to hrisEnabled field."
      }

      dimension: owner_id {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.account_owner_id ;;
      description: "User ID of the account owner, mapping to Salesforce Users"
    }

    dimension: account_id {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.account_id ;;
      description: "Vitally's unique ID for the account"
    }

    dimension: account_name {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.account_name ;;
      description: "Name of an account in Salesforce"
    }

    dimension: account_owner {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.account_owner_name ;;
      description: "The user's name          "
    }

    dimension: account_csm_segment {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.account_csm_segment ;;
      description: "Classification of the account for CS purposes          "
    }

    dimension: csm {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.csm_name ;;
      description: "CSM name."
    }

    dimension: csm_email {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.csm_email ;;
      description: "CSM email pulled from the SF_CSM_EMAIL in Salesforce          "
    }

    dimension: cs_customer_tier {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.cs_customer_tier ;;
      description: "Tier value captured in the sfdc.CS_Customer_Tier__c field"
      }

    dimension: account_owner_manager_name {
      type: string
      group_label: "Salesforce"
      sql: ${TABLE}.account_owner_manager_name ;;
      description: "The user's name "
    }

    dimension: annual_salary_usd {
      type: number
      group_label: "Payments/Salary"
      sql: ${TABLE}.annualized_compensation_estimated_usd ;;
      description: "Annual salary in USD"
    }

    dimension: payment_cycle_scale {
      type: string
      group_label: "Payments/Salary"
      sql: ${TABLE}.payment_cycle_scale ;;
      description: "Frequency of compensation payments"
    }

    dimension: compensation_scale {
      type: string
      group_label: "Payments/Salary"
      sql: ${TABLE}.compensation_scale ;;
      description: "Contract compensation scale"
    }

    dimension: annualized_compensation_estimated {
      group_label: "Compensation fields"
      type: number
      sql: ${TABLE}.annualized_compensation_estimated ;;
      description: "Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
    }

    dimension: annualized_compensation_estimated_usd {
      group_label: "Compensation fields"
      type: number
      sql: ${TABLE}.annualized_compensation_estimated_usd ;;
      description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
    }

    dimension: annualized_earnings {
      group_label: "Compensation fields"
      type: number
      sql: ${TABLE}.annualized_earnings ;;
      description: "It is the annualized amount, in local currency, for the contract's earnings based in the paid invoices
      for the last three months from the last paid invoice.        "
    }

    dimension: annualized_earnings_usd {
      group_label: "Compensation fields"
      type: number
      sql: ${TABLE}.annualized_earnings_usd ;;
      description: "It is the annualized amount, in USD, for the contract's earnings based in the paid invoices
      for the last three months from the last paid invoice. The field is pulled from invoice model already in USD (amount_usd)"
    }

    dimension_group: first_payment_at {
      type: time
      group_label: "Payments/Salary"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.first_payment_at ;;
      description: "Contract's first payment date"
    }

    dimension_group: last_payment_at {
      type: time
      group_label: "Payments/Salary"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.last_payment_at ;;
      description: "Last payment date for the contract"
    }


  dimension: is_abandoned_ic_contract {
    type: yesno
    group_label: "Contract fields"
    sql: ${TABLE}.is_abandoned_ic_contract_on_date ;;
    description: "Returns true if it has been more than 4 months since last invoice submission for that ic contract for the given date"
  }

  dimension: has_time_off_activity_last_90d {
    type: yesno
    group_label: "Contract fields"
    sql: ${TABLE}.has_time_off_activity_last_90d ;;
    description: "Boolean indicating whether there has been any time-off activity in the last 90 days for a given contract, using a rolling 90-day window"
  }


  dimension: ic_is_eligible_for_advance {
    type: yesno
    group_label: "Addon/Feature"
    sql: ${TABLE}.ic_is_eligible_for_advance_on_date ;;
    description: "Shows true if contract is eligible for deel advance. This is only available for ic"
  }





#}

  ##################
  #---PARAMETERS---#
  ##################

  parameter: timeframe_start_date {
    group_label: "Contract fields"
    type: date_time
    description: "Timeframe start date."
  }

  parameter: timeframe_end_date {
    type: date_time
    group_label: "Contract fields"
    description: "Timeframe end date."
  }

  parameter: timeframe_picker {
    group_label: "Contract fields"
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_date {
    type: string
    group_label: "Contract fields"
    sql:
        CASE
        WHEN {% parameter timeframe_picker %} = 'Date' THEN ${date_date}
        WHEN {% parameter timeframe_picker %} = 'Week' THEN ${date_week}
        WHEN {% parameter timeframe_picker %} = 'Month' THEN ${date_month}
        WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${date_quarter}
        END ;;
  }

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: date_contract_id {
    type: string
    group_label: "Contract fields"
    sql: concat(${date_raw}, ${contract_id}) ;;
  }

  dimension: is_start_date {
    type: yesno
    group_label: "Contract fields"
    sql: date_trunc('month', ${date_raw}) = date_trunc('month', {% parameter timeframe_start_date %}) ;;
  }

  dimension: is_end_date {
    type: yesno
    group_label: "Contract fields"
    sql: date_trunc('month', ${date_raw}) = date_trunc('month',{% parameter timeframe_end_date %}) ;;
  }

  dimension: is_between_start_end_date {
    type: yesno
    group_label: "Contract fields"
    sql: ${date_raw} between date_trunc('month', {% parameter timeframe_start_date %}) and last_day({% parameter timeframe_end_date %}) ;;
  }

  dimension: is_remote {
    type: yesno
    group_label: "Contract fields"
    sql: ${country} != ${hiring_country} ;;
  }

  dimension: is_new {
    type: yesno
    group_label: "Contract fields"
    sql: ${first_work_date_date} = ${date_date} ;;
  }

  dimension: is_ending {
    type: yesno
    group_label: "Contract fields"
    sql: ${completed_date} = ${date_date} ;;
  }

  ############
  #---SETS---#
  ############

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      admin_dash_link,
      contract_id,
      eor_contracts.employment_country,
      contract_status,
      contract.client_signed_date,
      employee_contract.contractor_signed_date,
      eor_contracts.actual_start_date,
      eor_contracts.employee_legal_name,
      eor_contracts.employee_email,
      company_name,
      client_name,
      client_email,
      eor_name
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    group_label: "Contract"
    drill_fields: [detail*]
  }

  measure: distinct_count {
    type: count_distinct
    group_label: "Contract"
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Count distinct contracts"
    drill_fields: [detail*]
  }

  measure: distinct_count_organizations {
    type: count_distinct
    group_label: "Organizations"
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Count distinct organizations"
    drill_fields: [detail*]
  }

  measure: total_annual_salary_usd {
    type: sum
    group_label: "Salary"
    sql: ${annual_salary_usd} ;;
  }

  measure: count_gp_contracts_using_time_off_monthly {
    group_label: "Time off measures"
    type: count_distinct
    sql: ${contract_id} ;;
    description: "The number of gp contracts this month that have used time-off in the last 90 days"
    filters: [contract_type_main: "gp", has_time_off_activity_last_90d: "yes"]
  }

  measure: count_eor_contracts_using_time_off_monthly {
    group_label: "Time off measures"
    type: count_distinct
    sql: ${contract_id} ;;
    description: "The number of eor contracts this month that have used time-off in the last 90 days"
    filters: [contract_type_main: "eor", has_time_off_activity_last_90d: "yes"]
  }

  measure: count_gp_contracts_active_monthly {
    group_label: "Time off measures"
    type: count_distinct
    sql: ${contract_id} ;;
    description: "The number of gp contracts that are active in the given month"
    filters: [contract_type_main: "gp", is_active_on_date: "yes"]
  }

  measure: count_eor_contracts_active_monthly {
    group_label: "Time off measures"
    type: count_distinct
    sql: ${contract_id} ;;
    description: "The number of eor contracts that are active in the given month"
    filters: [contract_type_main: "eor", is_active_on_date: "yes"]
  }

  measure: ratio_gp_active_monthly {
    group_label: "Time off measures"
    type: number
    value_format_name: percent_2
    description: "The percentage of active gp contracts that used time-off in the given month"
    sql: ${count_gp_contracts_using_time_off_monthly}/ NULLIF(${count_gp_contracts_active_monthly},0) ;;
  }

  measure: ratio_eor_active_monthly {
    group_label: "Time off measures"
    type: number
    value_format_name: percent_2
    description: "The percentage of active eor contracts that used time-off in the given month"
    sql: ${count_eor_contracts_using_time_off_monthly}/ NULLIF(${count_eor_contracts_active_monthly},0) ;;
  }

  measure: avg_annualized_earnings_usd {
    type: average
    label: "Average annualized earnings USD"
    group_label: "Compensation measures"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Average annualized earnings in USD."
  }

  measure: median_annualized_earnings_usd {
    type: median
    label: "Median annualized earnings USD"
    group_label: "Compensation measures"
    sql: ${annualized_earnings_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Median annualized earnings in USD."
  }

  measure: avg_annualized_compensation_usd {
    type: average
    label: "Average annualized compensation USD"
    group_label: "Compensation measures"
    sql: ${annualized_compensation_estimated_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Average annualized compensation in USD."
  }

  measure: median_annualized_compensation_usd {
    type: median
    label: "Median annualized compensation USD"
    group_label: "Compensation measures"
    sql: ${annualized_compensation_estimated_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
    description: "Median annualized compensation in USD."
  }

}


view: derived_active_entity_count {

  derived_table: {
    sql:
        select
          case
            when eor_name = 'Credit Control' then 'People 2.0'
            else eor_name
          end as eor_name,
          count(*) as total_count,
          rank() over (order by count(*) desc) AS rnk
        from "DBT_CONTRACTS"."FACT_CONTRACTS_ACTIVITY"
        where
          is_month_last_day_or_now = 1
          and date_trunc(month, date) = date_trunc(month, current_date())
        group by 1
        order by 2 desc
        ;;
  }

  measure: count {
    type: count
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}.eor_name ;;
  }

  dimension: total_count {
    type: number
    sql: ${TABLE}.total_count ;;
  }

  dimension: rnk {
    type: number
    sql: ${TABLE}.rnk ;;
  }

  dimension: ranked_eor_name {
    type: string
    sql:
        case
          when ${rnk} < 10 THEN '0'|| ${rnk} || ') ' || ${eor_name}
          else ${rnk} || ') ' || ${eor_name}
        end ;;
  }
}

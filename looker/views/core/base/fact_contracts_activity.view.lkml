view: fact_contracts_activity {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_contracts_activity
   -- if prod -- analytics.core.fact_contracts_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'EOR & IC Data Analytics Team' ;;
## Created date:18/09/24;;
## Updated date:18/09/24;;
## Description: 'This view consolidates main data points that exists at Contract granularity for each calendar day ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: "Analyzed date"
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension_group: date {
    type: time
    group_label: "Analyzed date"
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
    sql: ${TABLE}.date ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    group_label: "Analyzed date"
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Whether the date is the last day of the given month or the current date"
  }

  dimension: contract_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "ID of the contract. Unique identifier."
  }

  dimension: contract_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Contract_oid from contracts table"
  }

  dimension: client_legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "This is the legal entity id that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: contract_owning_legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.contract_owning_legal_entity_id ;;
    description: "The legal entity id that the contract is legally tied to.
Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types."
  }

  dimension: client_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.client_profile_id ;;
    description: "Profile id of the deel admin managing the contract in the client side. FK to the profile table when profile_type = client."
  }

  dimension: worker_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.worker_profile_id ;;
    description: "ID of the worker profile. Valid for all worker types. FK to the profile table."
  }

  dimension: organization_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization that the worker works for. FK to the organizations table."
  }

  dimension: hris_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.hris_profile_id ;;
    description: "ID of hris profile that the worker has for this contract in Deel platform. FK to the hris_profiles table."
  }

  dimension: team_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.team_id ;;
    description: "ID of the team of the organization that the worker works in. FK to the teams table."
  }

  dimension: worker_name_birthdate_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.worker_name_birthdate_id ;;
    description: "Generated person identifier based on first and last name and birth date. This can be used to identify the person across different organizations even when the hris_profile_id, user_id, profile_id changes."
  }

  dimension: contract_type {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: contract_type_main {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: contract_type_group {
    type: string
    group_label: "Contract Core Info"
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
    c. CMOD: contractor_outside_deel
    4. PEO: peo"
  }

  dimension: business_unit {
    group_label: "Contract Core Info"
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "This field is under TESTING - Field to categorize data by different business categories within Deel. This field is utilizing the contract type to map to business categories."
  }

  dimension: primary_product_code {
    group_label: "Contract Core Info"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The product code of the primary product, as written in Salesforce's Product 2 object (e.g. EOR)"
  }

  dimension: contract_status {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_status ;;
    description: "Status of the contract shown in Deel platform"
  }

  dimension: admin_dash_link {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.admin_dash_link ;;
    description: "Contract admin dashboard link"
  }

  dimension: job_title_name {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.job_title_name ;;
    description: "Job title written during the contract creation."
  }

  dimension: country {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_country ;;
    description: "Country where the contract is legally based (employment country).
IC contracts will show tax residency country as a proxy as they don't have this concept."
  }

  dimension: state {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_state ;;
    description: "State where the contract is legally based (employment country).
This information is collected only for some countries like US or CA etc."
  }

  dimension: contract_owning_legal_entity_country {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_owning_legal_entity_country ;;
    description: "Country of the legal entity that the contract is legally tied to.
Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types."
  }

  dimension: contract_owning_legal_entity_deel_region {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_owning_legal_entity_deel_region ;;
    description: "Deel Region of the legal entity country that the contract is legally tied to.
Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types."
  }

  dimension: client_legal_entity_country {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.client_legal_entity_country ;;
    description: "Country of the legal entity that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: is_usp_embedded_contract {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_usp_embedded_contract ;;
    description: "TRUE for US Payroll (USP) contracts, also called Embedded Payroll. USP is not a type of contract in itself, it is a global payroll contract, but with specificities of the payroll process "
  }

  dimension: is_likely_fake_contract {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_likely_fake_contract ;;
    description: "Flag indicating if contract is probably fake based on having hit one of the hard-coded rules (i.e. containing at least one of the substrings 'test', 'TBD', 'TBC', 'sample', 'example', 'fake') or based on whether the contract has been flagged as fake upon manual review."
  }

  dimension_group: created_at {
    type: time
    group_label: "Contract Main Milestones"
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
    description: "Date when contract was created."
  }

  dimension_group: invitation_date {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.invitation_date ;;
    description: "Date when email invitation was sent to contract"
  }

  dimension_group: sign_up_date {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sign_up_date ;;
    description: "Date when contract completed sign-up onboarding step"
  }

  dimension_group: additional_docs_submitted_date {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.additional_docs_submitted_date ;;
    description: "Date when contract completed Additional Docs submission onboarding step"
  }

  dimension_group: compliance_docs_submitted_date {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.compliance_docs_submitted_date ;;
    description: "Date when contract completed Compliance docs submission onboarding step"
  }

  dimension_group: bank_details_completed_date {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.bank_details_completed_date ;;
    description: "Date when contract completed Bank details submission onboarding step"
  }

  dimension_group: worker_signed_at {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_signed_at ;;
    description: "Date when worker signed the contract."
  }

  dimension_group: client_signed_at {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_signed_at ;;
    description: "Date when client signed the contract."
  }

  dimension_group: first_work_date {
    type: time
    group_label: "Contract Main Milestones"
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
    description: "Date when the employment starts"
  }

  dimension: last_work_date {
    type: date
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.last_work_date ;;
    description: "Date when the employment finsihes. Only available for hris and gp contracts."
  }

  dimension_group: last_login_date {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_login_date ;;
    description: "Date when the worker last logs in to platform."
  }

  dimension_group: actual_end_date {
    type: time
    group_label: "Contract Main Milestones"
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
    description: "Date when the employment ends       "
  }

  dimension_group: end_date {
    type: time
    group_label: "Contract Main Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.end_date ;;
    description: "Date when the employment ends. In case of missing the end date, the expected end date will be stored"
  }

  dimension_group: activated_at {
    type: time
    group_label: "Contract Main Milestones"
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
    description: "Timestamp when the contract got activated.
    [Activation rules](https://wiki.deel.network/i/18544)"
  }

  dimension_group: deactivated_at {
    type: time
    group_label: "Contract Main Milestones"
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
    description: "Timestamp when the contract got deactivated.
    [Activation rules](https://wiki.deel.network/i/18544)"
  }

  dimension: is_active_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_active_on_date ;;
    description: "Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation."
  }

  dimension: is_contract_created_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_contract_created_on_date ;;
    description: "Boolean indicating if the contract was created on a given date."
  }

  dimension: has_time_off_activity_last_180d {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.has_time_off_activity_last_180d ;;
    description: "Boolean indicating whether there has been any time-off activity in the last 180 days for a given contract, using a rolling 180-day window"
  }

  dimension: is_new_contract {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_new_contract ;;
    description: "Boolean flag to identify if a contract is new. We count contracts as new on the day of activation."
  }

  dimension: is_worker_invited_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_worker_invited_on_date ;;
    description: "Boolean indicating if the contract was invited to Deel via email on a given date"
  }

  dimension: is_sign_up_completed_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_sign_up_completed_on_date ;;
    description: "Boolean indicating if the contract completed the sign-up onboarding step on a given date."
  }

  dimension: is_additional_docs_completed_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_additional_docs_completed_on_date ;;
    description: "Boolean indicating if the contract completed the Additional Docs Submission onboarding step on a given date."
  }

  dimension: is_compliance_docs_completed_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_compliance_docs_completed_on_date ;;
    description: "Boolean indicating if the contract contract completed the Compliance Docs Submission onboarding step on a given date."
  }

  dimension: is_bank_details_completed_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_bank_details_completed_on_date ;;
    description: "Boolean indicating if the contract contract completed the Bank Details Submission onboarding step on a given date."
  }

  dimension: is_worker_signature_completed_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_worker_signature_completed_on_date ;;
    description: "Boolean indicating if the contract was signed by the worker on a given date."
  }

  dimension: is_client_signature_completed_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_client_signature_completed_on_date ;;
    description: "Boolean indicating if the contract was signed by the client on a given date.      "
  }

  dimension: is_first_day_of_work {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_first_day_of_work ;;
    description: "Boolean flag to identify if a contract began work on a given day. This field correlates to the start_date value associated with the contract.   "
  }

  dimension: is_last_day_of_work {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_last_day_of_work ;;
    description: "Boolean indicating if the last day of employment happens on a given date. This is only available for gp and hris contracts."
  }

  dimension: is_last_day_of_login {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_last_day_of_login ;;
    description: "Boolean indicating if the worker has the last login to the platform on a given date."
  }

  dimension: is_contract_ended_on_date {
    type: yesno
    group_label: "Contract Main Milestones"
    sql: ${TABLE}.is_contract_ended_on_date ;;
    description: "Boolean flag to identify if a contract stopped work on a given day. This field correlates to the end_date value associated with the contract.  "
  }

  dimension: ic_is_contract_payable_current_month {
    type: yesno
    group_label: "Contract IC specific info"
    sql: ${TABLE}.ic_is_contract_payable_current_month ;;
    description: "Shows true if the ic contract is payable in the given month"
  }

  dimension: is_abandoned_ic_contract_on_date {
    type: yesno
    group_label: "Contract IC specific info"
    sql: ${TABLE}.is_abandoned_ic_contract_on_date ;;
    description: "Returns true if it has been more than 4 months since last invoice submission for that ic contract for the date of concern"
  }

  dimension: ic_has_misclassification_signal {
    type: yesno
    group_label: "Contract IC specific info"
    sql: ${TABLE}.ic_has_misclassification_signal ;;
    description: "Boolean flag to identify if contract has a missclassification signal"
  }

  dimension: ic_is_paid_outside_of_deel {
    type: yesno
    group_label: "Contract IC specific info"
    sql: ${TABLE}.ic_is_paid_outside_of_deel ;;
    description: "Boolean flag to indicate that contractor is paid through external payment provider"
  }

  dimension: ic_is_multirate_active_on_date {
    type: yesno
    group_label: "Contract IC specific info"
    sql: ${TABLE}.ic_is_multirate_active_on_date ;;
    description: "Boolean flag to identify if the ic contract has multirate active on the given date"
  }

  dimension: count_total_invoices_paid_at_per_worker {
    type: number
    group_label: "Contract IC specific info"
    sql: ${TABLE}.count_total_invoices_paid_at_per_worker ;;
    description: "Total number of invoices paid per worker"
  }

  dimension: cor_count_automatic_approvals_on_date {
    type: number
    group_label: "Contract COR specific info"
    sql: ${TABLE}.cor_count_automatic_approvals_on_date ;;
    description: "Number of automatic COR approvals made per the given contract and given date"
  }

  dimension: is_cor_lite {
    type: yesno
    group_label: "Contract COR specific info"
    sql: ${TABLE}.is_cor_lite ;;
    description: "Flag to indicate if the agreement is assigned by Deel. Indicates if this is COR lite."
  }

  dimension: cor_count_manual_approvals_on_date {
    type: number
    group_label: "Contract COR specific info"
    sql: ${TABLE}.cor_count_manual_approvals_on_date ;;
    description: "Number of manual COR approvals made per the given contract and given date"
  }

  dimension: eor_name {
    type: string
    group_label: "Contract EOR specific info"
    sql: ${TABLE}.eor_name ;;
    description: "EOR short name - used for analytical purposes.      "
  }

  dimension: eor_has_work_visa {
    type: yesno
    group_label: "Contract EOR specific info"
    sql: ${TABLE}.eor_has_work_visa ;;
    description: "TBD; Presumably indicates if the EOR offers work visas"
  }

  dimension: eor_type {
    type: string
    group_label: "Contract EOR specific info"
    sql: ${TABLE}.eor_type ;;
    description: "Type of EOR (Employer of Record)."
  }

  dimension: eor_termination_type {
    type: string
    group_label: "Contract EOR specific info"
    sql: ${TABLE}.eor_termination_type ;;
    description: "Type of the termination that eor contract has"
  }

  dimension: eor_employment_country {
    type: string
    group_label: "Contract EOR specific info"
    sql: ${TABLE}.eor_employment_country ;;
    description: "Country of employment"
  }

  dimension: eor_is_payroll_active {
    type: yesno
    group_label: "Contract EOR specific info"
    sql: ${TABLE}.eor_is_payroll_active ;;
    description: "Boolean showing whether the eor contract has an active payroll "
  }

  dimension: eor_is_internal {
    type: yesno
    group_label: "Contract EOR specific info"
    sql: ${TABLE}.eor_is_internal ;;
    description: "Boolean flag to identify if contract is deel internal eor contract. "
  }

  dimension: is_shielded {
    type: yesno
    group_label: "Contract COR specific info"
    sql: ${TABLE}.is_shielded ;;
    description: "Boolean flag to identify if contract is shielded. Only IC contracts can be shielded."
  }

  dimension: ic_is_premium_active_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.ic_is_premium_active_on_date ;;
    description: "Shows true if the premium feature is enabled for the contract on the analyzed date    "
  }

  dimension: has_mobility_management_fee_subscription {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_mobility_management_fee_subscription ;;
    description: "Indicates if a contract has a subscription in mobility.subscriptions      "
  }

  dimension: has_background_check {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_background_check ;;
    description: "True if the contract is associated with a background check      "
  }

  dimension: has_multiple_signatories {
    type: yesno
    group_label: "Contract IC specific info"
    sql: ${TABLE}.has_multiple_signatories ;;
    description: "Shows true if the contract was created with multiple client signatories. This is currently an ic only feature."
  }

  dimension: ic_is_eligible_for_advance_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.ic_is_eligible_for_advance_on_date ;;
    description: "Shows true if contract is eligible for deel advance. This is only available for ic.        "
  }

  dimension: has_nda_active_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_nda_active_on_date ;;
    description: "Shows whether there is any ndas active related to this contract"
  }

  dimension: has_dpa_active_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_dpa_active_on_date ;;
    description: "Shows whether there is any dpa active related to this contract"
  }

  dimension: has_hofy_active_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_hofy_active_on_date ;;
    description: "Shows whether there is any hofy equipment active related to this contract"
  }

  dimension: has_travel_insurance_active_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_travel_insurance_active_on_date ;;
    description: "Shows whether there is any travel_insurance active related to this contract"
  }

  dimension: has_coworking_accesses_active_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_coworking_accesses_active_on_date ;;
    description: "Shows whether there is any coworking access active related to this contract"
  }

  dimension: has_provided_equipment_active_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_provided_equipment_active_on_date ;;
    description: "Shows whether there is any provided equipment active related to this contract "
  }

  dimension: has_ic_health_insurance_on_date {
    type: yesno
    group_label: "Contract Addons/Features"
    sql: ${TABLE}.has_ic_health_insurance_on_date ;;
    description: "Shows true if the ic health insurance is active for the contract on the analyzed date"
  }

  dimension: job_title {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }

  dimension: job_title_clean {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.job_title_clean ;;
    description: "Includes clean job title from the steps in salary insights pipeline. Null when job_title is null"
  }

  dimension: job_title_clean_grouped {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.job_title_clean_grouped ;;
    description: "Includes grouped job title from the steps in salary insights pipeline. Null in many cases          "
  }

  dimension: seniority_level_clean {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.seniority_level_clean ;;
    description: "Includes the final seniority level to be used, which is either the one from dim_contracts table or the one extracted from job_title.
    In the cases where neither of this information is available, it is assumed to be 2 (mid seniority level)"
  }

  dimension: is_job_title_extracted {
    type: yesno
    group_label: "Employment Terms"
    sql: ${TABLE}.is_job_title_extracted ;;
    description: "True if job title is extracted from transformation.dbt.internal_jobtitles, False if not"
  }

  dimension: is_seniority_level_reliable {
    type: yesno
    group_label: "Employment Terms"
    sql: ${TABLE}.is_seniority_level_reliable ;;
    description: "False if no information about seniority level available and the value becomes 2 (mid seniority level), True otherwise.          "
  }

  dimension: is_seniority_level_extracted {
    type: yesno
    group_label: "Employment Terms"
    sql: ${TABLE}.is_seniority_level_extracted ;;
    description: "True if seniority level is extracted from job title, False if not"
  }

  dimension: is_hourly_compensation {
    type: yesno
    group_label: "Employment Terms"
    sql: ${TABLE}.is_hourly_compensation ;;
    description: "TRUE if the contract has hourly compensation scale"
  }

  dimension: compensation_currency {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.compensation_currency ;;
    description: "Currency chosen by the contract in the term of employment to receive the money"
  }

  dimension: compensation_scale {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.compensation_scale ;;
    description: "Contract compensation scale"
  }

  dimension: compensation_rate {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.compensation_rate ;;
    description: "The compensation rate (gross value) in contract payment currency"
  }

  dimension: compensation_rate_usd {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.compensation_rate_usd ;;
    description: "The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)"
  }

  dimension: annualized_compensation_estimated {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.annualized_compensation_estimated ;;
    description: "Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: annualized_compensation_estimated_usd {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.annualized_compensation_estimated_usd ;;
    description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: annualized_earnings {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.annualized_earnings ;;
    description: "It is the annualized amount, in local currency, for the contract's earnings based in the paid invoices
    for the last three months from the last paid invoice.        "
  }

  dimension: annualized_earnings_usd {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.annualized_earnings_usd ;;
    description: "It is the annualized amount, in USD, for the contract's earnings based in the paid invoices
    for the last three months from the last paid invoice. The field is pulled from invoice model already in USD (amount_usd)"
  }

  dimension: annualized_earnings_usd_365d_ago {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.annualized_earnings_usd_365d_ago ;;
    description: "It is the annualized amount, in USD, for the contract's earnings based in the paid invoices for the last three months from the last paid invoice.
    The field is pulled from invoice model already in USD (amount_usd). Amount from last 365 days in order to create cohort analysis on compensation data."
  }

  dimension: payment_cycle_scale {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.payment_cycle_scale ;;
    description: "Cycle scale from work statements      "
  }

  dimension_group: first_payment_at {
    type: time
    group_label: "Payments and Invoices"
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
    group_label: "Payments and Invoices"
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

  dimension: is_first_day_of_payment {
    type: yesno
    group_label: "Payments and Invoices"
    sql: ${TABLE}.is_first_day_of_payment ;;
    description: "Boolean indicating if the first day of payment happens on a given date"
  }

  dimension: is_last_day_of_payment {
    type: yesno
    group_label: "Payments and Invoices"
    sql: ${TABLE}.is_last_day_of_payment ;;
    description: "Boolean indicating if the last day of payment happens on a given date      "
  }

  dimension: worker_name {
    type: string
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_name ;;
    description: "Full name of the worker."
  }

  dimension: worker_email {
    type: string
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_email ;;
    description: "Email of the worker."
  }

  dimension: worker_country {
    type: string
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_country ;;
    description: "The country where the worker is based. This could be different than contarct country."
  }

  dimension: worker_date_of_birth {
    type: date
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_date_of_birth ;;
    description: "DOB of the person linked to the hris profile"
  }

  dimension: worker_nationality {
    type: string
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_citizen_country ;;
    description: "Country of citizenship. If worker has multiple nationalities, then just one of them is displayed here"
  }

  dimension: worker_tax_residence_country {
    type: string
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_tax_residence_country ;;
    description: "Tax residency country of the worker. This can sometimes be different than contract_country for edge cases. Only 1 tax residency country is asked on platform.y"
  }

  dimension: worker_residential_country {
    type: string
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_residential_country ;;
    description: "The main address worker resides."
  }

  dimension: worker_gender {
    type: string
    group_label: "Worker Fields"
    sql: ${TABLE}.worker_gender ;;
    description: "Cleaned-up version of gender data"
  }

  dimension: is_working_remotely {
    type: yesno
    group_label: "Worker Fields"
    sql: ${TABLE}.is_working_remotely ;;
    description: "Shows true if the peo and eor worker is marked as remote/wfh or if the other worker types have residential country
    that differs from contract owning legal entity country."
  }

  dimension: client_name {
    type: string
    group_label: "Client Fields"
    sql: ${TABLE}.client_name ;;
    description: "Full name of the deel admin in the client side that manages this contract."
  }

  dimension: client_email {
    type: string
    group_label: "Client Fields"
    sql: ${TABLE}.client_email ;;
    description: "Email of the deel admin in the client side that manages this contract."
  }

  dimension: client_country {
    type: string
    group_label: "Client Fields"
    sql: ${TABLE}.client_country ;;
    description: "The country of the deel admin in the client side that manages this contract."
  }

  dimension: company_name {
    type: string
    group_label: "Organizations"
    sql: ${TABLE}.company_name ;;
    description: "The name of the organization when registering on Deel platform"
    }

    dimension: hiring_country {
    type: string
    group_label: "Organizations"
    sql: ${TABLE}.hiring_country ;;
    description: "Derived field for where the hiring country of the contract is.          "
    }

    dimension: organization_country_code {
    type: string
    group_label: "Organizations"
    sql: ${TABLE}.organization_country_code ;;
    description: "2 letter org country code"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Organizations"
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce"
  }

  dimension: company_segment {
    type: string
    group_label: "Organizations"
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce"
  }

  dimension: industry {
    type: string
    group_label: "Organizations"
    sql: ${TABLE}.industry ;;
    description: "The industry the account's company is in"
  }

  dimension: first_payment_date {
    type: date
    group_label: "Organizations"
    sql: ${TABLE}.first_payment_date ;;
    description: "Date of the first paid invoice per organization (only consider type PAYMENT)"
  }

  dimension_group: deel_hr_access_status_changed_at {
    type: time
    group_label: "Organizations"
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

  dimension: account_owner_id {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_owner_id ;;
    description: "Id of the account owner"
  }

  dimension: account_id {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_id ;;
    description: "Vitally's unique ID for the account"
  }

  dimension: account_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_name ;;
    description: "Name of an account in Salesforce"
  }

  dimension: account_owner_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_owner_name ;;
    description: "Name of the account owner"
  }

  dimension: account_csm_segment {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_csm_segment ;;
    description: "CS Client Segmentation of an account, based on a mix of metrics like customer size and revenue contribution
    [Documentation Link](https://docs.google.com/document/d/1IZM-KdvNQ5WAGhFrg5xirB8bMD7SW3SeJZ70tKwoXXE/edit#heading=h.suzd1yj36vjt)"
  }

  dimension: csm_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_name ;;
    description: "Csm name"
  }

  dimension: csm_email {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_email ;;
    description: "Csm email      "
  }

  dimension: cs_customer_tier {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.cs_customer_tier ;;
    description: "Tier value captured in the sfdc.CS_Customer_Tier__c field"
  }

  dimension: account_owner_manager_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_owner_manager_name ;;
    description: "Manager name of the account owner"
  }

#}

}

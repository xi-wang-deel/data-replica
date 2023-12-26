view: dim_contracts {
  sql_table_name: dbt_contracts.dim_contracts ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:12/18/23;;
## Updated date:12/18/23;;
## Description:'Main view for data at contract granularity.';;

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

#Core Contract fields

  dimension: contract_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.contract_id ;;
    group_label: "Unique key"
    description: "Numerical contract ID from Deel platform"
  }

  dimension: contract_oid {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: creator_profile_id {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.creator_profile_id ;;
    description: "Contract creator profile ID"
  }

  dimension: hris_profile_id {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to profile on hris_profiles table"
  }

  dimension: job_title_id {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.job_title_id ;;
    description: "Job title ID"
  }

  dimension: seniority_id {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.seniority_id ;;
    description: "Seniority ID"
  }

  dimension: template_id {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.template_id ;;
    description: "Contract template ID"
  }

  dimension: custom_template_id {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.custom_template_id ;;
    description: "Id of the custom agreement used to create the contract"
  }

  dimension: shield_msa_contract_id {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.shield_msa_contract_id ;;
    description: "Id of the MSA contract"
  }

  dimension: national_register_number {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.national_register_number ;;
    description: "National register number"
  }

  dimension: admin_dash_link {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.admin_dash_link ;;
    description: "Contract admin dashboard link"
  }

  dimension: name {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.name ;;
    description: "Contract(or) Name"
  }

  dimension: job_title_name {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.job_title_name ;;
    description: "Name of the contract's job title"
  }

  dimension: contract_type_main {
    type: string
    group_label: "Contract Core"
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
    group_label: "Contract Core"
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

  dimension: contract_type {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: status {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.status ;;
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

  dimension: people_list_status {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.people_list_status ;;
    description: "Is the status that shows up in App People List for each workers status"
  }

  dimension: currency {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.currency ;;
    description: "Payment currency of the contract"
  }

  dimension: state {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.state ;;
    description: "Country state (location) of the contract"
  }

  dimension: country {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.country ;;
    description: "Contract country"
  }

  dimension: timezone {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.timezone ;;
    description: "Contract timezone"
  }

  dimension: who_reports {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.who_reports ;;
    description: "Flag to identify who is allowed to submit work"
  }

  dimension: note {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.note ;;
    description: "Note attached to contract"
  }

  dimension: description {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.description ;;
    description: "detailed explanation termination reason"
  }

  dimension: special_clause {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.special_clause ;;
    description: "Special Clauses description"
  }

  dimension: pdf {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.pdf ;;
    description: "Contract PDF"
  }

  dimension: attachment {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.attachment ;;
    description: "Contract attachments"
  }

  dimension: current_tags {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.current_tags ;;
    description: "Name from the tags object"
  }

  dimension: days_to_start_bucket {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.days_to_start_bucket ;;
    description: "Distribution bucket for days until contract start date"
  }

  dimension: termination_notice_days_group {
    type: string
    group_label: "Contract Core"
    sql: ${TABLE}.termination_notice_days_group ;;
    description: "Bucket for which the contract's termination notice days fits into"
  }

  dimension: time_to_countersign {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.time_to_countersign ;;
    description: "Time elapsed to countersign contract"
  }

  dimension: days_to_start {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.days_to_start ;;
    description: "Days until contract start date"
  }

  dimension: termination_notice_days {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.termination_notice_days ;;
    description: "Amount of days for notice before termination"
  }

  dimension: withholding_tax_percentage {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.withholding_tax_percentage ;;
    description: "Withholding tax rate for the contract"
  }

  dimension: approves {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.approves ;;
    description: "Number of approves required"
  }

  dimension: is_main_income {
    type: yesno
    group_label: "Contract Core"
    sql: ${TABLE}.is_main_income ;;
    description: "Boolean flag to identify if contract is main income of contractor."
  }

  dimension: is_contractor_invited {
    type: number
    group_label: "Contract Core"
    sql: ${TABLE}.is_contractor_invited ;;
    description: "Boolean flag to identify if contractor invitation has been sent"
  }

  dimension: may_have_equity {
    type: yesno
    group_label: "Contract Core"
    sql: ${TABLE}.may_have_equity ;;
    description: "Boolean flag to identify if contract could have equity"
  }

  dimension_group: signed_completion_date {
    group_label: "Contract Core"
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
    sql: ${TABLE}.signed_completion_date ;;
    description: "Contract completion date, signed"
  }

  dimension_group: initial_effective_date {
    group_label: "Contract Core"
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
    sql: ${TABLE}.initial_effective_date ;;
    description: "The start date when the contract was first signed"
  }

  dimension_group: effective_date {
    group_label: "Contract Core"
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
    sql: ${TABLE}.effective_date ;;
    description: "Date when contract becomes effective (start date)"
  }

  dimension: first_sign {
    group_label: "Contract Core"
    type: string
    sql: ${TABLE}.first_sign ;;
    description: "First party to sign contract (client/contractor)"
  }

  dimension_group: additional_information_reviewed_at {
    group_label: "Contract Core"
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
    sql: ${TABLE}.additional_information_reviewed_at ;;
    description: "Date when additional information was reviewed"
  }

  dimension_group: completion_date {
    type: time
    group_label: "Contract Core"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completion_date ;;
    description: "Date of (estimated) contract completion"
  }

  dimension_group: completed_at {
    group_label: "Contract Core"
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
    sql: ${TABLE}.completed_at ;;
    description: "Date of (actual) contract completion"
  }

  dimension_group: created_at {
    group_label: "Contract Core"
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
    description: " "
  }

  dimension_group: updated_at {
    group_label: "Contract Core"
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
    sql: ${TABLE}.updated_at ;;
    description: " "
  }

  dimension: team_id {
    group_label: "Contract Derived"
    type: number
    sql: ${TABLE}.team_id ;;
    description: "Team ID"
  }

  dimension: employee_or_contractor_name {
    type: string
    group_label: "Contract Derived"
    sql: ${TABLE}.employee_or_contractor_name ;;
    description: "Name of employee or contractor"
  }

  dimension: invited_employee_or_contractor_email {
    type: string
    group_label: "Contract Derived"
    sql: ${TABLE}.invited_employee_or_contractor_email ;;
    description: "Contractor email when sending invitation"
  }

  dimension: i9_sections_1_status {
    type: string
    group_label: "Contract Derived"
    sql: ${TABLE}.i9_sections_1_status ;;
    description: "I9 section 1 status"
  }

  dimension: i9_sections_2_status {
    type: string
    group_label: "Contract Derived"
    sql: ${TABLE}.i9_sections_2_status ;;
    description: "I9 section 2 status"
  }

  dimension: seniority_name {
    type: string
    group_label: "Contract Derived"
    sql: ${TABLE}.seniority_name ;;
    description: "Job seniority name"
  }

  dimension: seniority_level {
    type: number
    group_label: "Contract Derived"
    sql: ${TABLE}.seniority_level ;;
    description: "Job seniority level"
  }

  dimension: contract_po_number {
    type: string
    group_label: "Contract Derived"
    sql: ${TABLE}.contract_po_number ;;
    description: "PO number attached to the contract from contract custom fields."
  }

  dimension: created_date_category {
    type: string
    group_label: "Contract Derived"
    sql: ${TABLE}.created_date_category ;;
    description: "Category for contract creation date (created in the last 30 days or +30 days ago)"
  }

  dimension: is_active_now {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.is_active_now ;;
    description: "Boolean showing whether the contract is currently active or not"
  }

  dimension: is_shielded {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.is_shielded ;;
    description: "Boolean flag to identify if contract is shielded"
  }

  dimension: is_premium {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.is_premium ;;
    description: "Boolean flag to identify if contract is premium"
  }

  dimension: has_mobility_management_fee_subscription {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.has_mobility_management_fee_subscription ;;
    description: "Indicates if a contract has a subscription in mobility.subscriptions"
  }

  dimension: has_benefits {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.has_benefits ;;
    description: "Boolean flag to identify contacts with benefits"
  }

  dimension: was_in_mass_upload {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.was_in_mass_upload ;;
    description: "True if the contract was created using the mass upload tool from the add people page"
  }

  dimension: has_background_check {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.has_background_check ;;
    description: "True if the contract is associated with a background check"
  }

  dimension: has_pending_ws {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.has_pending_ws ;;
    description: "Boolean flag to identify if the contract has pending work statement"
  }

  dimension: is_eligible_for_advance {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.is_eligible_for_advance ;;
    description: "True if contractor is eligible for deel advance"
  }

  dimension: has_work_submitted_payg {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.has_work_submitted_payg ;;
    description: "Indicates if a payg contract has work submitted during current month. Criteria:
    status not in ('new', 'not_payable', 'declined') and type not in ('deduction', 'time_off')"
  }

  dimension: is_w9_tax_form_required {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.is_w9_tax_form_required ;;
    description: "Boolean flag to identify if w9 tax form is required"
  }

  dimension: has_w9_tax_form_uploaded {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.has_w9_tax_form_uploaded ;;
    description: "Boolean flag to identify if w9 tax form is uploaded"
  }

  dimension: has_start_date_on_creation {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.has_start_date_on_creation ;;
    description: "Boolean flag to identify if the contract had any start date during contract creation"
  }

  dimension: has_end_date_on_creation {
  type: yesno
    group_label: "Contract Derived"
  sql: ${TABLE}.has_end_date_on_creation ;;
  description: "Boolean flag to identify if the contract had any end date during contract creation"
  }

  dimension: is_only_missing_country {
  type: yesno
  group_label: "Contract Derived"
  sql: ${TABLE}.is_only_missing_country ;;
  description: "Boolean flag to identify if contract is missing country data"
  }

  dimension: is_only_missing_seniority {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.is_only_missing_seniority ;;
    description: "Boolean flag to identify if contract is missing seniority data"
  }

  dimension: is_only_missing_jobtitle {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.is_only_missing_jobtitle ;;
    description: "Boolean flag to identify if contract is missing job title data"
  }

  dimension: has_misclassification_signal {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}."has_misclassification_signal" ;;
    description: "Boolean returns true if hris profile has a misclassification_assessment"
  }

  dimension_group: latest_misclassification_signal_created_at {
    type: time
    group_label: "Contract Derived"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    description: "Timestamp for the latest misclassification singal"
    sql: CAST(${TABLE}."LATEST_MISCLASSIFICATION_ASSESSMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: country_specific_check_items_done {
    type: yesno
    group_label: "Contract Derived"
    sql: ${TABLE}.country_specific_check_items_done ;;
    description: "Boolean flag to identify if contract has completed country specific items"
  }

  dimension: ic_paid_work_last_complete_month {
    type: number
    group_label: "Contract Derived"
    sql: ${TABLE}.ic_paid_work_last_complete_month ;;
    description: "Total amount paid to the contractor for the submitted work in the last complete month (USD)"
  }

  dimension_group: last_status_updated_at {
    type: time
    group_label: "Contract Derived"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_status_updated_at ;;
    description: "Timestamp of last update of status field         "
  }

  dimension_group: activated_at {
    type: time
    group_label: "Contract Derived"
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
    group_label: "Contract Derived"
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

  dimension: eor_team_id {
    type: number
    group_label: "EOR Contracts"
    sql: ${TABLE}.eor_team_id ;;
    description: "EOR Team ID"
  }

  dimension: employee_profile_id {
    type: number
    group_label: "EOR Contracts"
    sql: ${TABLE}.employee_profile_id ;;
    description: "Link to profile table"
  }

  dimension: has_work_visa {
    type: yesno
    group_label: "EOR Contracts"
    sql: ${TABLE}.has_work_visa ;;
    description: "Boolean flag to identify if worker has work visa from contract object"
  }

  dimension: eor_start_date_buffer {
    type: number
    group_label: "EOR Contracts"
    sql: ${TABLE}.eor_start_date_buffer ;;
    description: "Buffer for start date of eor employee"
  }

  dimension: eor_expected_pay_date {
    type: date
    group_label: "EOR Contracts"
    sql: ${TABLE}.eor_expected_pay_date ;;
    description: "Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records"
  }

  dimension: gp_start_date {
    type: date
    group_label: "GP Contracts"
    sql: ${TABLE}.gp_start_date ;;
    description: "Start date written in employment terms for gp"
  }

  dimension: rate {
    type: string
    group_label: "GP Contracts"
    sql: ${TABLE}.rate ;;
    description: "Rate from employment terms for gp"
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}.contractor_profile_id ;;
    description: "Contractor profile ID"
  }

  dimension: contractor_user_id {
    type: number
    group_label: "Contractors"
    sql: ${TABLE}.contractor_user_id ;;
    description: "User id of the contractor"
  }

  dimension: invited_contractor_email {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.invited_contractor_email ;;
    description: "Contractor email when sending invitation"
  }

  dimension: contractor_profile_type {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_profile_type ;;
    description: "Profile type of the contractor"
  }

  dimension: contractor_name {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_name ;;
    description: "generated full name"
  }

  dimension: contractor_signature {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_signature ;;
    description: "Contractor signature"
  }

  dimension: contractor_job_title {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_job_title ;;
    description: "          "
  }

  dimension: contractor_email {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_email ;;
    description: "user email address (not being used anymore)          "
  }

  dimension: contractor_country {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_country ;;
    description: "The user's country          "
  }

  dimension: contractor_legal_company_name {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_legal_company_name ;;
    description: "Legal company name where the contractor is working"
  }

  dimension: contractor_company_country {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_company_country ;;
    description: "Contractor's company's country"
  }

  dimension: contractor_domain {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_domain ;;
    description: " "
  }

  dimension: contractor_kyc {
    type: string
    group_label: "Contractors"
    sql: ${TABLE}.contractor_kyc ;;
    description: " "
  }

  dimension: is_latest_contract_for_contractor {
    type: yesno
    group_label: "Contractors"
    sql: ${TABLE}.is_latest_contract_for_contractor ;;
    description: "Boolean flag (true/false) to identify if contract is latest contract"
  }

  dimension_group: contractor_signed_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_signed_at ;;
    description: "Contractor signature date"
  }

  dimension_group: contractor_signed_at_updated_date {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_signed_at_updated_date ;;
    description: "Updated contractor signature date "
  }

  dimension_group: contractor_edd1_approval_date {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_edd1_approval_date ;;
    description: "Date of edd1 approval"
  }

  dimension_group: contractor_invited_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_invited_at ;;
    description: "Timestamp of the last invitation sent by the creator of the contract (client) to the other signing party (contractor)"
  }

  dimension_group: contractor_email_onboarded_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_email_onboarded_at ;;
    description: "Date when an email started to use the platform or was deemed Onboarded"
  }

  dimension_group: contractor_first_client_invoice_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_first_client_invoice_at ;;
    description: "The first instance when the user pays or gets paid through Deel"
  }

  dimension_group: contractor_last_login_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_last_login_at ;;
    description: "Last login from contracor"
  }

  dimension_group: contractor_last_paid_invoice_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_last_paid_invoice_at ;;
    description: "Timestamp when of the last paid invoice"
  }

  dimension_group: contractor_profile_blocked_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_profile_blocked_at ;;
    description: "Timestamp when the contractor profile was blocked"
  }

  dimension_group: contractor_created_at {
    type: time
    group_label: "Contractors"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contractor_created_at ;;
    description: " "
  }

  dimension: client_profile_id {
    type: number
    group_label: "Clients"
    sql: ${TABLE}.client_profile_id ;;
    description: "Client profile ID"
  }

  dimension: client_legal_entity_id {
    type: number
    group_label: "Clients"
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "Client legal entity ID"
  }

  dimension: client_user_id {
    type: number
    group_label: "Clients"
    sql: ${TABLE}.client_user_id ;;
    description: "User id of the client"
  }

  dimension: invited_client_email {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.invited_client_email ;;
    description: "Client email when sending invitation"
  }

  dimension: client_profile_type {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_profile_type ;;
    description: "Profile type"
  }

  dimension: client_name {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_name ;;
    description: "generated full name"
  }

  dimension: client_signature {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_signature ;;
    description: "Client signature"
  }

  dimension: client_job_title {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_job_title ;;
    description: "          "
  }

  dimension: client_email {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_email ;;
    description: "user email address (not being used anymore)          "
  }

  dimension: client_country {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_country ;;
    description: "The user's country          "
  }

  dimension: client_legal_company_name {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_legal_company_name ;;
    description: "Legal company name"
  }

  dimension: client_company_country {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_company_country ;;
    description: "Company country"
  }

  dimension: client_domain {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_domain ;;
    description: " "
  }

  dimension: client_kyc {
    type: string
    group_label: "Clients"
    sql: ${TABLE}.client_kyc ;;
    description: " "
  }

  dimension_group: client_signed_at {
    type: time
    group_label: "Clients"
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
    description: "Client signature date"
  }

  dimension_group: client_edd1_approval_date {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_edd1_approval_date ;;
    description: "Edd1 approval date"
  }

  dimension_group: client_invited_at {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_invited_at ;;
    description: "Timestamp of the last invitation sent by the creator of the contract (contractor) to the other signing party (client)"
  }

  dimension_group: client_created_at {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_created_at ;;
    description: " "
  }

  dimension_group: client_email_onboarded_at {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_email_onboarded_at ;;
    description: "Date when an email started to use the platform or was deemed Onboarded"
  }

  dimension_group: client_first_client_invoice_at {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_first_client_invoice_at ;;
    description: "The first instance when the user pays or gets paid through Deel"
  }

  dimension_group: client_last_login_at {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_last_login_at ;;
    description: "Last login timestamp"
  }

  dimension_group: client_last_paid_invoice_at {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_last_paid_invoice_at ;;
    description: "Timestamp of last paid invoice"
  }

  dimension_group: client_profile_blocked_at {
    type: time
    group_label: "Clients"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.client_profile_blocked_at ;;
    description: "Timestamp when the contractor profile was blocked "
  }

  dimension: organization_id {
    type: number
    group_label: "Organization"
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
  }

  dimension: company_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.company_name ;;
    description: "The name of the organization when registering on Deel platform"
    }

    dimension: legal_company_name_clean {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.legal_company_name_clean ;;
    description: "Clean legal name of an organization          "
    }

    dimension: company_size_segment {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce          "
    }

    dimension: company_segment {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce  "
    }

    dimension: industry {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.industry ;;
    description: "The industry the account's company is in"
  }

  dimension: legal_entity_country_code {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.legal_entity_country_code ;;
    description: "Country code of the legal entity of the organization with the most active contracts          "
  }

  dimension: first_payment_date {
    type: date
    group_label: "Organization"
    sql: ${TABLE}.first_payment_date ;;
    description: "Date of the first paid invoice per organization (only consider type PAYMENT)          "
  }

  dimension_group: deel_hr_access_status_changed_at {
    type: time
    group_label: "Organization"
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
    description: "When the organization most recently gained or lost access to HRIS features. Related to hrisEnabled field"
    }

    dimension: confidence {
    type: string
    group_label: "Salary and Payments"
    sql: ${TABLE}.confidence ;;
    description: "Confidence level from salaryinsights table"
  }

  dimension: payment_cycle_scale {
    type: string
    group_label: "Salary and Payments"
    sql: ${TABLE}.payment_cycle_scale ;;
    description: "Cycle scale from work statements"
  }

  dimension: payment_cycle_status {
    type: string
    group_label: "Salary and Payments"
    sql: ${TABLE}.payment_cycle_status ;;
    description: "Contract's payment cycle status"
  }

  dimension: month_scaling {
    type: number
    group_label: "Salary and Payments"
    sql: ${TABLE}.month_scaling ;;
    description: "Month scaling for the contract (1 for monthly, 2 for semimonthly, etc.)"
  }

  dimension: salary_histogram_bucket {
    type: number
    group_label: "Salary and Payments"
    sql: ${TABLE}.salary_histogram_bucket ;;
    description: "Salary distribution bucket for which the contract's salary fits into"
  }

  dimension: is_salary_insight_match {
    type: yesno
    group_label: "Salary and Payments"
    sql: ${TABLE}.is_salary_insight_match ;;
    description: "Boolean flag to identify if contract is match for salary insights product"
  }

  dimension_group: first_payment_at {
    type: time
    group_label: "Salary and Payments"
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
    group_label: "Salary and Payments"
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

  dimension_group: next_payment_due_at {
    type: time
    group_label: "Salary and Payments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.next_payment_due_at ;;
    description: "Contract's next payment due date"
  }

  dimension: owner_id {
    type: string
    group_label: "Salesforce"
    sql: ${TABLE}.owner_id ;;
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
    sql: ${TABLE}.account_owner ;;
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
    sql: ${TABLE}.csm ;;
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

    dimension: account_owner_user_name {
    type: string
    group_label: "Salesforce"
    sql: ${TABLE}.account_owner_user_name ;;
    description: "The user's name"
  }

  dimension: account_owner_manager_name {
    type: string
    group_label: "Salesforce"
    sql: ${TABLE}.account_owner_manager_name ;;
    description: "The user's name "
  }

  dimension: is_contract_terminated {
    type: yesno
    group_label: "Terminations"
    sql: ${TABLE}.is_contract_terminated ;;
    description: "Boolean showing whether the contract is terminated or not"
  }

  dimension: termination_desciption {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.termination_desciption ;;
    description: "Termination reason"
  }

  dimension: termination_reason {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.termination_reason ;;
    description: "name of termination reason"
  }

  dimension_group: termination_created_at {
    type: time
    group_label: "Terminations"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.termination_created_at ;;
    description: "Timestamp when the termination is created"
  }

  dimension_group: termination_updated_at {
    type: time
    group_label: "Terminations"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.termination_updated_at ;;
    description: "Timestamp when the termination is updated"
  }

  dimension: latest_hourly_report_type {
    type: string
    group_label: "Hourly report"
    sql: ${TABLE}.latest_hourly_report_type ;;
    description: "Type of the last line item"
  }

  dimension: latest_hourly_report_status {
    type: string
    group_label: "Hourly report"
    sql: ${TABLE}.latest_hourly_report_status ;;
    description: "Status of the last line item"
  }

  dimension_group: latest_hourly_report_reported_at {
    type: time
    group_label: "Hourly report"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_hourly_report_reported_at ;;
    description: "When the last line item was reported"
  }

  dimension: latest_edd1_status {
    type: string
    group_label: "Edd Screenings"
    sql: ${TABLE}.latest_edd1_status ;;
    description: "Status of the last edd1 screening"
  }

  dimension_group: latest_edd1_created_at {
    type: time
    group_label: "Edd Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_edd1_created_at ;;
    description: "Timestamp of creation of the last edd1 screening"
  }

  dimension_group: latest_edd1_updated_at {
    type: time
    group_label: "Edd Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_edd1_updated_at ;;
    description: "Timestamp of update of the last edd1 screening"
  }

  dimension: latest_edd2_status {
    type: string
    group_label: "Edd Screenings"
    sql: ${TABLE}.latest_edd2_status ;;
    description: "Status of the last edd1 screening"
  }

  dimension_group: latest_edd2_created_at {
    type: time
    group_label: "Edd Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_edd2_created_at ;;
    description: "Timestamp of creation of the last edd1 screening"
  }

  dimension_group: latest_edd2_updated_at {
    type: time
    group_label: "Edd Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_edd2_updated_at ;;
    description: "Timestamp of update of the last edd1 screening"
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

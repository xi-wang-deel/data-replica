view: dim_ic_contracts {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.dim_ic_contracts
   -- if prod -- analytics.contracts.dim_ic_contracts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:02/03/25;;
## Updated date:05/03/25;;
## Description:'This is the SSOT view for IC Contract information';;

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      contract_id,
      admin_dash_link,
      organization.company_name,
      account_owner.user_name,
      organization.account_name,
      client_profile_id,
      worker_profile_id,
      creator_profile_id,
      time_to_countersign,
      contract_type_group,
      status,
      created_at_time,
      updated_at_time,
      client_signed_at_time,
      worker_signed_at_time,
    ]
  }

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_id {
    type: number
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical ID for the table record"
  }

  dimension: contract_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables."
  }

  dimension: hris_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to profile on hris_profiles table. Most accurate way to identify a single worker."
  }

  dimension: hris_profile_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hris_profile_oid ;;
    description: "Oid for each hris profile."
  }

  dimension: creator_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.creator_profile_id ;;
    description: "Contract creator profile ID. FK to profile table to get the profile that created this contract."
  }

  dimension: worker_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.worker_profile_id ;;
    description: "This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
    For eor contracts, this shows the contractor_profile_id of the corresponding employee contract"
  }

  dimension: worker_user_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.worker_user_id ;;
    description: "This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
    For eor contracts, this shows the contractor_profile_id of the corresponding employee contract"
  }

  dimension: client_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.client_profile_id ;;
    description: "Id that corresponds to the client profile. This is the profile where profile_type = client in profile table.
    Client profiles are individuals (e.g. HR person) with an organization that have some superior rights in Deel platform."
  }

  dimension: legal_client_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.legal_client_profile_id ;;
    description: "This field shows the legal client responsible for that contract. Eg: legal client of shielded contracts is Alex Bouaziz while
    the client_profile_id shows the real client (the HR or Deel Admin person of the organization that the shield contractor is working for)"
  }

  dimension: client_user_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.client_user_id ;;
    description: "The id associated with a user's account which can contain more than a user profile id
    associated with it. This is only used in the back-end of the app"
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

  dimension: organization_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Related id to the organization table. Unique identifier of an organization."
  }

  dimension: team_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.team_id ;;
    description: "Id of the team that the worker belongs to. Reference to the team table."
  }

  dimension: job_title_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.job_title_id ;;
    description: "Identifier of the Job Title. Note: this does not actually have a 1:1 relationship with job_title."
  }

  dimension: seniority_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.seniority_id ;;
    description: "ID of the seniority level the worker is assigned in the given contract."
  }

  dimension: template_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.template_id ;;
    description: "Unique identifier of contract template used"
  }

  dimension: custom_template_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.custom_template_id ;;
    description: "Id of the custom agreement used to create the contract"
  }

  dimension: termination_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.termination_id ;;
    description: "Unique identifier of the contract termination, if the contract has been terminated or is in the process of termination."
  }

  dimension: termination_reason_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.termination_reason_id ;;
    description: "Id of the termination reason. Doesn't exist for eor contracts."
  }

  dimension: termination_impact_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.termination_impact_id ;;
    description: "Technical identifier of the termination impact"
  }

  dimension: account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.account_id ;;
    description: "Vitally's unique ID for the account"
  }

  dimension: account_owner_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.account_owner_id ;;
    description: "Id of the account owner"
  }

  dimension: msa_unique_key {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.msa_unique_key ;;
    description: "Unique key consisting of the Contract ID and its corresponding MSA (Master Service Agreement)"
  }

  dimension: msa_contract_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.msa_contract_id ;;
    description: "ID of the MSA contract. Can be joined to stg_deel_public__contract. Not available for EOR MSA's."
  }

  dimension: shield_msa_contract_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.shield_msa_contract_id ;;
    description: "Id of the shield MSA contract. This is the contract complementing the shielded ic contract."
  }

  dimension: msa_document_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.msa_document_id ;;
    description: "Document ID of the MSA contract. Can be joined to stg_deel_public__supporting_legal_documents. Only available for IC (Shield) and EOR MSA's."
  }

  dimension: signature_request_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.signature_request_id ;;
    description: "FK to the signatures table. This is not null when this contract has multiple client signatories requested to sign. Only valid for ic contracts."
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
    description: "Type of contract (payg tasks, time based, etc.). This type includes all types of contracts (agreements, MSAs etc. as well) that exists in contract table."
  }

  dimension: contract_type_group {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_type_group ;;
    description: "Shows the type of contract. There are 4 main contract type groupings deel has;
    1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
    2. EOR: eor
    3. GP: global_payroll
    4. HRIS: hris_direct_employee
    5. PEO: peo
    6. CMOD: contractor_outside_deel (Contractors managed outside of Deel)"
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

  dimension: status {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.status ;;
    description: "Current contract status. One of the following values:

    | status                        | description                                |
    |-------------------------------|--------------------------------------------|
    | new                           | Contract is new                            |
    | onboarding                    | Contract is onboarding                     |
    | under_review                  | Contract is under review                   |
    | processing_payment            | Contract is processing payment             |
    | in_progress                   | Contract is in progress                    |
    | awaiting_deposit_payment      | Contract is awaiting deposit payment       |
    | waiting_for_employee_contract | Contract is waiting for employee contract  |
    | waiting_for_client_payment    | Contract is waiting for client payment     |
    | waiting_for_eor_sign          | Contract is waiting for EOR signature      |
    | waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
    | waiting_for_employee_sign     | Contract is waiting for employee signature |
    | waiting_for_client_sign       | Contract is waiting for client signature   |
    | completed                     | Contract is completed                      |
    | user_cancelled                | Contract has been cancelled by the user    |
    | rejected                      | Contract has been rejected                 |"
  }

  dimension: is_currently_draft {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_currently_draft ;;
    description: "Flag indicating if the contract is currently in draft. It is the case if the contract is in
    stg_deel_public__draft_contracts model"
  }

  dimension_group: last_status_updated_at {
    type: time
    group_label: "Contract Core Info"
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
    description: "Timestamp of last update of contract.status field"
  }

  dimension: is_active_now {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_active_now ;;
    description: "Boolean showing whether the contract is currently active or not
    Activity rules:
    https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
  }

  dimension: admin_dash_link {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.admin_dash_link ;;
    description: "Link to the contract in admin dashboard/platform"
  }

  dimension: contract_name {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.name ;;
    description: "Name given to this contract, sometimes can be the name of the worker."
  }

  dimension: job_title_name {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.job_title_name ;;
    description: "Name of the job title that the worker is hired for within this contract."
  }

  dimension: seniority_name {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.seniority_name ;;
    description: "Job seniority name"
  }

  dimension: seniority_level {
    type: number
    group_label: "Employment Terms"
    sql: ${TABLE}.seniority_level ;;
    description: "Job seniority level"
  }

  dimension: business_unit {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.business_unit ;;
    description: "This field is under TESTING - Field to categorize data by different business categories within Deel. This field is utilizing the contract type to map to business categories.          "
  }

  dimension: primary_product_code {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.primary_product_code ;;
    description: "The product code of the primary product, as written in Salesforce's Product 2 object (e.g. EOR)  "
  }

  dimension: contract_state {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_state ;;
    description: "State where the contract is legally based (employment country).
    This information is collected only for some countries like US or CA etc."
  }

  dimension: contract_country {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_country ;;
    description: "Country where the contract is legally based (employment country).
    IC contracts will show tax residency country as a proxy as they don't have this concept."
  }

  dimension: client_legal_entity_country {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.client_legal_entity_country ;;
    description: "Country of the legal entity that the worker is doing the work for.
    Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: contract_owning_legal_entity_country {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_owning_legal_entity_country ;;
    description: "Country of the legal entity that the contract is legally tied to.
    Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types."
  }

  dimension: timezone {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.timezone ;;
    description: "Contract timezone"
  }

  dimension: who_reports {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.who_reports ;;
    description: "Flag to identify who is allowed to submit work"
  }

  dimension: note {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.note ;;
    description: "Note attached to contract"
  }

  dimension: scope {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.description ;;
    description: "Contract description"
  }

  dimension: pdf {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.pdf ;;
    description: "Contract PDF"
  }

  dimension: people_list_status {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.people_list_status ;;
    description: "Is the status that shows up in App People List for each workers status"
  }

  dimension: hiring_objective {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.hiring_objective ;;
    description: "Reason for hiring the given IC or EOR contract. Applies to IC and EOR only."
  }

  dimension: hiring_objective_details {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.hiring_objective_details ;;
    description: "Extended details on the reason for hiring the given IC or EOR contract (nullable field). Applies to IC and EOR only."
  }

  dimension: i9_sections_1_status {
    type: string
    group_label: "Taxes and Compliance"
    sql: ${TABLE}.i9_sections_1_status ;;
    description: "I9 section 1 status"
  }

  dimension: i9_sections_2_status {
    type: string
    group_label: "Taxes and Compliance"
    sql: ${TABLE}.i9_sections_2_status ;;
    description: "I9 section 2 status"
  }

  dimension: count_reporting_projects {
    type: number
    group_label: "Contract Core Info"
    sql: ${TABLE}.count_reporting_projects ;;
    description: "Number of reporting projects attached to the contract"
  }

  dimension: count_multirate_projects {
    type: number
    group_label: "Contract Core Info"
    sql: ${TABLE}.count_multirate_projects ;;
    description: "Number of multirate projects linked to the contract"
  }

  dimension: was_in_mass_upload {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.was_in_mass_upload ;;
    description: "True if the contract was created using the mass upload tool from the add people page"
  }

  dimension: has_required_docs {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.has_required_docs ;;
    description: "Shows whether the contract has required documents   "
  }

  dimension: is_latest_contract_for_worker {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_latest_contract_for_worker ;;
    description: "Boolean flag (true/false) to identify if contract is latest contract"
  }

  dimension: contract_fields_skip_reasons {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_fields_skip_reasons ;;
    description: "Reasons to skip the fields during contract creation flow entered in the admin platform."
  }

  dimension: is_contract_created_via_api {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_contract_created_via_api ;;
    description: "Flag whether a contract is created via Deel API."
  }

  dimension: is_initiating_contract_of_transition_flow {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_initiating_contract_of_transition_flow ;;
    description: "Shows true if the given contract was the old contract initiating a transition to different contract type using the contract transition feature."
  }

  dimension: is_created_through_contract_transition_flow {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_created_through_contract_transition_flow ;;
    description: "Shows true if the given contract was initiated using the contract transition feature."
  }

  dimension: is_created_through_vms {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_created_through_vms ;;
    description: "Flag indicating if the given contract is created through the vms flow (vendor management system)."
  }

  dimension: rank_of_contract {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.rank_of_contract ;;
    description: "Rank of contracts per worker_name_birthdate_id based on the activation date of the contracts."
  }

  dimension: contract_creator_profile_type {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_creator_profile_type ;;
    description: "The type of the user profile that the given contract was created by. (Worker, Client or Other)"
  }

  dimension: is_first_activated_contract_of_organization {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_first_activated_contract_of_organization ;;
    description: "Boolean showing true if the given contract is the first ever activated contract of the organization."
  }

  dimension: is_likely_fake_contract {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_likely_fake_contract ;;
    description: "Flag indicating if contract is probably fake based on having hit one of the hard-coded rules
    (i.e. containing at least one of the substrings test, TBC, TBD, sample, example, fake)
    or
    based on whether the contract has been flagged as fake upon manual review."
  }

  dimension_group: created_at {
    type: time
    group_label: "Contract Milestones"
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
    description: "Timestamp when the termination record is created"
  }

  dimension: created_date_category {
    type: string
    group_label: "Contract Milestones"
    sql: ${TABLE}.created_date_category ;;
    description: "Category for contract creation date (created in the last 30 days or +30 days ago)"
  }

  dimension: first_sign {
    type: string
    group_label: "Contract Milestones"
    sql: ${TABLE}.first_sign ;;
    description: "First party to sign contract (client/contractor)"
  }

  dimension: time_to_countersign {
    type: number
    group_label: "Contract Milestones"
    sql: ${TABLE}.time_to_countersign ;;
    description: "Time elapsed to countersign (worker + client) contract"
  }

  dimension_group: activated_at {
    type: time
    group_label: "Contract Milestones"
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
    description: "Date when the contract got activated. Activity is defined by each product vertical for each contract type and can vary depending on the
    contract type concerned.
    Activity rules:
    https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
  }

  dimension_group: deactivated_at {
    type: time
    group_label: "Contract Milestones"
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
    description: "Date when the contract got deactivated. Deactivation is defined by each product vertical for each contract type and can vary depending on the
    contract type concerned.
    Activity rules:
    https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
  }

  dimension_group: start_date {
    type: time
    group_label: "Contract Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.start_date ;;
    description: "Date when the employment starts"
  }

  dimension_group: effective_date {
    type: time
    group_label: "Contract Milestones"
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
    description: "Date when contract becomes effective (start date)."
  }

  dimension: days_to_effective {
    type: number
    group_label: "Contract Milestones"
    sql: ${TABLE}.days_to_effective ;;
    description: "Days until contract effective date"
  }

  dimension: days_to_effective_bucket {
    type: string
    group_label: "Contract Milestones"
    sql: ${TABLE}.days_to_effective_bucket ;;
    description: "Distribution bucket for days until contract start date"
  }

  dimension_group: expected_end_date {
    type: time
    group_label: "Contract Milestones"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.expected_end_date ;;
    description: "Date when the employment is expected to end          "
  }

  dimension_group: actual_end_date {
    type: time
    group_label: "Contract Milestones"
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
    description: "Date when the employment ends"
  }

  dimension_group: end_date {
    type: time
    group_label: "Contract Milestones"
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

  dimension_group: invitation_date {
    type: time
    group_label: "Contract Milestones"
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
    group_label: "Contract Milestones"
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
    group_label: "Contract Milestones"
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
    group_label: "Contract Milestones"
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
    group_label: "Contract Milestones"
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

  dimension_group: updated_at {
    type: time
    group_label: "Contract Milestones"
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
    description: "Timestamp when the termination record is updated"
  }

  dimension: ic_is_main_income {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.ic_is_main_income ;;
    description: "Boolean flag to identify if contract is main income of contractor."
  }

  dimension: ic_special_clause {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.ic_special_clause ;;
    description: "Special Clauses description for ic contracts (if any)"
  }

  dimension: ic_attachment {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.ic_attachment ;;
    description: "Contract attachments for ic contracts"
  }

  dimension: ic_withholding_tax_percentage {
    type: number
    group_label: "Taxes and Compliance"
    sql: ${TABLE}.ic_withholding_tax_percentage ;;
    description: "Withholding tax rate for the contract"
  }

  dimension: ic_is_w9_tax_form_required {
    type: yesno
    group_label: "Taxes and Compliance"
    sql: ${TABLE}.ic_is_w9_tax_form_required ;;
    description: "Boolean flag to identify if w9 tax form is required"
  }

  dimension: ic_has_w9_tax_form_uploaded {
    type: yesno
    group_label: "Taxes and Compliance"
    sql: ${TABLE}.ic_has_w9_tax_form_uploaded ;;
    description: "Boolean flag to identify if w9 tax form is uploaded"
  }

  dimension: ic_has_misclassification_signal {
    type: yesno
    group_label: "Taxes and Compliance"
    sql: ${TABLE}.ic_has_misclassification_signal ;;
    description: "Boolean flag to identify if contract has a missclassification signal."
  }

  dimension_group: ic_latest_misclassification_signal_created_at {
    type: time
    group_label: "Taxes and Compliance"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ic_latest_misclassification_signal_created_at ;;
    description: "Timestamp of when the misclassifcation signal was created"
  }


  dimension: is_abandoned_ic_contract {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_abandoned_ic_contract ;;
    description: "Returns true if it has been more than 4 months since last invoice submission for that ic contract."
  }

  dimension: ic_is_premium_active {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.ic_is_premium_active ;;
    description: "Boolean flag to identify if the contract has active premium at the moment. Only ic contracts can have premium."
  }

  dimension: is_contract_misclassification_assesment_eligible {
    type: yesno
    group_label: "Taxes and Compliance"
    sql: ${TABLE}.is_contract_misclassification_assesment_eligible ;;
    description: ""
  }

  dimension: ic_is_multirate_active {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.ic_is_multirate_active ;;
    description: "Flag indicating if the ic contract has a multi rate nature active at the moment"
  }

  dimension: ic_is_used_in_line_item_approval_framework {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.ic_is_used_in_line_item_approval_framework ;;
    description: "Shows true if the given contract had line items that is using the new approval framework."
  }

  dimension: is_contract_creation_approval_policy_used {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.is_contract_creation_approval_policy_used ;;
    description: "True if the contract had an approved contract creation approval policy."
  }

  dimension_group: shield_sow_client_signed_at {
    type: time
    group_label: "COR"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.shield_sow_client_signed_at ;;
    description: "The timestamp that the client signed the shield sow."
  }

  dimension: shield_has_early_termination_mta {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.shield_has_early_termination_mta ;;
    description: "Shows true if the shielded (COR) contract has mutual agreement for early termination."
  }

  dimension: is_shielded {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_shielded ;;
    description: "Boolean flag to identify if contract is an IC shielded (COR). Shielded contracts can not be downgraded to normal contracts."
  }

  dimension: has_background_check {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_background_check ;;
    description: "True if the contract is associated with a background check"
  }

  dimension: has_mobility_management_fee_subscription {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_mobility_management_fee_subscription ;;
    description: "Indicates if a contract has a subscription in mobility.subscriptions"
  }

  dimension: has_nda_active {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_nda_active ;;
    description: "Shows whether there is any ndas active related to this contract"
  }

  dimension: has_dpa_active {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_dpa_active ;;
    description: "Shows whether there is any dpa active related to this contract"
  }

  dimension: has_hofy_active {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_hofy_active ;;
    description: "Shows whether there is any hofy equipment active related to this contract"
  }

  dimension: has_provided_equipment_active {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_provided_equipment_active ;;
    description: "Shows whether there is any active provided equipment related to this contract"
  }

  dimension: has_travel_insurance_active {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_travel_insurance_active ;;
    description: "Shows whether there is any travel_insurance active related to this contract"
  }

  dimension: has_coworking_accesses_active {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_coworking_accesses_active ;;
    description: "Shows whether there is any coworking access active related to this contract"
  }

  dimension: ic_has_health_insurance {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.ic_has_health_insurance ;;
    description: "Shows true if the contract has ic health insurance attached to it."
  }

  dimension: compensation_currency {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.compensation_currency ;;
    description: "Currency chosen during contract creation for the term of employment to receive the money."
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
    description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale          "
  }

  dimension: is_hourly_compensation {
    type: yesno
    group_label: "Employment Terms"
    sql: ${TABLE}.is_hourly_compensation ;;
    description: "TRUE if the compensation scale is HOURLY"
  }

  dimension: job_title_clean {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.job_title_clean ;;
    description: "Includes clean job title from the steps in salary insights pipeline. Null when job_title is null"
  }

  dimension: seniority_level_clean {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.seniority_level_clean ;;
    description: "Includes the final seniority level to be used, which is either the one from dim_contracts table or the one extracted from job_title.
    In the cases where neither of this information is available, it is assumed to be 2 (mid seniority level)"
  }

  dimension: job_title_clean_grouped {
    type: string
    group_label: "Employment Terms"
    sql: ${TABLE}.job_title_clean_grouped ;;
    description: "Includes grouped job title from the steps in salary insights pipeline. Null in many cases          "
  }

  dimension_group: compensation_effective_date {
    type: time
    group_label: "Employment Terms"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.compensation_effective_date ;;
    description: "The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts          "
  }

  dimension: payment_cycle_scale {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.payment_cycle_scale ;;
    description: "Payment cycle scale of the contract (one of monthly, weekly, biweekly, semimonthly)."
  }

  dimension: paid_work_last_complete_month_amount_usd {
    type: number
    group_label: "Payments and Invoices"
    sql: ${TABLE}.paid_work_last_complete_month_amount_usd ;;
    description: "Total amount, in USD, paid in the last completed month for each contract. Last completed month will be the month before the month for the current date"
  }

  dimension: has_pending_ws {
    type: yesno
    group_label: "Payments and Invoices"
    sql: ${TABLE}.has_pending_ws ;;
    description: "Boolean flag to identify if the contract has pending work statement."
  }

  dimension: has_work_submitted_payg {
    type: yesno
    group_label: "Payments and Invoices"
    sql: ${TABLE}.has_work_submitted_payg ;;
    description: "Indicates if a payg contract has work submitted during current month. Criteria:
    status not in ('new', 'not_payable', 'declined') and type not in ('deduction', 'time_off')"
  }

  dimension: new_or_renewal_payment {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.new_or_renewal_payment ;;
    description: "The values could be:
    1. new: for the cycles with the first payment/payroll cycle for each worker contract
    2. renewal: for the cycles that is not the first payment/payroll cycle for each worker contract
    3. not paid: identify the cycles that were not paid"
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

  dimension_group: next_payment_due_at {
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
    sql: ${TABLE}.next_payment_due_at ;;
    description: "Contract's next payment due date"
  }

  dimension: latest_hourly_report_type {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.latest_hourly_report_type ;;
    description: "Type of the last line item from hourly report table"
  }

  dimension: latest_hourly_report_status {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.latest_hourly_report_status ;;
    description: "Status of the last line item from hourly report table"
  }

  dimension_group: latest_hourly_report_reported_at {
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
    sql: ${TABLE}.latest_hourly_report_reported_at ;;
    description: "When the last line item was reported in hourly report table"
  }

  dimension: worker_profile_type {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_profile_type ;;
    description: "Type of the worker according to the contract type they have.
    contractor: profile_type = contractor and is_employee = false
    employee (eor):profile_type = contractor and is_employee = true
    hris_direct_employee: profile_type = hris_direct_employee
    direct_employee (gp): profile_type = direct_employee
    peo_employee: profile_type = peo_employee
    Note: If there are multiple contracts associated with a single profile, this value shows the truth of the original profile table.
    eg. contract 1: ic and contract 2: eor ->> worker_profile_type = 'employee' as there is only 1 profile for both contracts."
  }

  dimension: worker_first_name {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_first_name ;;
    description: "First name"
  }

  dimension: worker_middle_name {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_middle_name ;;
    description: "Middle name"
  }

  dimension: worker_last_name {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_last_name ;;
    description: "Last name/ surname / family name"
  }

  dimension: worker_email {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_email ;;
    description: "Worker's Email Address"
  }

  dimension: worker_citizen_country {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_citizen_country ;;
    description: "Country of citizenship. If worker has multiple nationalities, then just one of them is displayed here. "
  }

  dimension: worker_residential_country {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_residential_country ;;
    description: "The main address worker resides."
  }

  dimension: worker_tax_residence_country {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_tax_residence_country ;;
    description: "Tax residency country of the worker. This can sometimes be different than contract_country for edge cases.
    Only 1 tax residency country is asked on platform.  "
  }

  dimension: worker_domain {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_domain ;;
    description: "Domain of the profile"
  }

  dimension: worker_kyc {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_kyc ;;
    description: ""
  }

  dimension: is_worker_invited {
    type: yesno
    group_label: "Worker Details"
    sql: ${TABLE}.is_worker_invited ;;
    description: "Boolean flag to identify if worker invitation has been sent"
  }

  dimension: is_working_remotely {
    type: yesno
    group_label: "Worker Details"
    sql: ${TABLE}.is_working_remotely ;;
    description: "Shows true if the peo and eor worker is marked as remote/wfh or if the other worker types have residential country
    that differs from contract owning legal entity country."
  }

  dimension: invited_worker_email {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.invited_worker_email ;;
    description: "Worker email when sending invitation"
  }

  dimension: worker_signature {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_signature ;;
    description: "Signature of the worker."
  }

  dimension_group: worker_signed_at {
    type: time
    group_label: "Worker Details"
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
    description: "Date when the worker signed the contract."
  }

  dimension_group: worker_created_at {
    type: time
    group_label: "Worker Details"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_created_at ;;
    description: "Timestamp when the profile record is created"
  }

  dimension_group: worker_email_onboarded_at {
    type: time
    group_label: "Worker Details"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_email_onboarded_at ;;
    description: "Date when an email started to use the platform or was deemed Onboarded"
  }

  dimension_group: worker_last_login_at {
    type: time
    group_label: "Worker Details"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_last_login_at ;;
    description: "Timestamp of last login attempt of the worker. This doesn't cover the mobile logins where users select trust this device option as
    this is not recognized as new login."
  }

  dimension: client_profile_type {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.client_profile_type ;;
    description: "The type of profile, e.g. client, contractor, direct_employee etc."
  }

  dimension: client_name {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.client_name ;;
    description: "Generated full name of the worker"
  }

  dimension: client_email {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.client_email ;;
    description: "User email address (not being used anymore)"
  }

  dimension: client_domain {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.client_domain ;;
    description: "Domain of the profile"
  }

  dimension: client_job_title {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.client_job_title ;;
    description: "Job title"
  }

  dimension: client_kyc {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.client_kyc ;;
    description: ""
  }

  dimension: client_signature {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.client_signature ;;
    description: "Client (profile_type = client) signature"
  }

  dimension_group: client_signed_at {
    type: time
    group_label: "Client (Admin) Details"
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
    description: "Date when the client signed the contract."
  }

  dimension_group: ic_client_invited_at {
    type: time
    group_label: "Client (Admin) Details"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ic_client_invited_at ;;
    description: "Timestamp of the last invitation sent by the creator of the contract (contractor) to the other signing party (client)"
  }

  dimension: invited_client_email {
    type: string
    group_label: "Client (Admin) Details"
    sql: ${TABLE}.invited_client_email ;;
    description: "Client email (profile = client) when sending invitation"
  }

  dimension_group: client_created_at {
    type: time
    group_label: "Client (Admin) Details"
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
    description: "Timestamp when the profile record is created"
  }

  dimension_group: client_email_onboarded_at {
    type: time
    group_label: "Client (Admin) Details"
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

  dimension_group: client_last_login_at {
    type: time
    group_label: "Client (Admin) Details"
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
    description: "Last login date of to the platform by the client profile (Admin) "
  }

  dimension: company_size_segment {
    type: string
    group_label: "Organization Details"
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce"
  }

  dimension: company_segment {
    type: string
    group_label: "Organization Details"
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce"
  }

  dimension: industry {
    type: string
    group_label: "Organization Details"
    sql: ${TABLE}.industry ;;
    description: "The industry the account's company is in"
  }

  dimension: org_first_payment_date {
    type: date
    group_label: "Organization Details"
    sql: ${TABLE}.org_first_payment_date ;;
    description: "First payment date made by the organization"
  }

  dimension_group: deel_hr_access_status_changed_at {
    type: time
    group_label: "Organization Details"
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

  dimension: time_from_client_entity_to_contract_creation_days {
    type: number
    group_label: "Organization Details"
    sql: ${TABLE}.time_from_client_entity_to_contract_creation_days ;;
    description: "Days between the creation of the client's legal entity and the creation of the contract"
  }

  dimension: account_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_name ;;
    description: "Name of an account in Salesforce"
  }

  dimension: account_csm_segment {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_csm_segment ;;
    description: "CS Client Segmentation of an account, based on a mix of metrics like customer size and revenue contribution

    [Documentation Link](https://docs.google.com/document/d/1IZM-KdvNQ5WAGhFrg5xirB8bMD7SW3SeJZ70tKwoXXE/edit#heading=h.suzd1yj36vjt)"
  }

  dimension: cs_customer_tier {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.cs_customer_tier ;;
    description: "Tier value captured in the sfdc.CS_Customer_Tier__c field"
  }

  dimension: account_owner_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_owner_name ;;
    description: "Name of the account owner"
  }

  dimension: is_account_owner_active {
    type: yesno
    group_label: "Salesforce Fields"
    sql: ${TABLE}.is_account_owner_active ;;
    description: "True if the account owner is active atm"
  }

  dimension: account_owner_products {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_owner_products ;;
    description: "Products of account owner"
  }

  dimension: account_owner_manager_id {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_owner_manager_id ;;
    description: "Id of the manager of the account owner"
  }

  dimension: account_owner_manager_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.account_owner_manager_name ;;
    description: "Manager name of the account owner"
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
    description: "Csm email"
  }

  dimension: csm_manager_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_manager_name ;;
    description: "Csm's manager name"
  }

  dimension: csm_manager_email {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_manager_email ;;
    description: "Csm's manager email"
  }

  dimension: csm_senior_manager_name {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_senior_manager_name ;;
    description: "Csm's senior manager name"
  }

  dimension: csm_senior_manager_email {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_senior_manager_email ;;
    description: "Csm's senior manager name"
  }

  dimension: csm_segment {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_segment ;;
    description: "Csm segment"
  }

  dimension: csm_title {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_title ;;
    description: "Csm title"
  }

  dimension: csm_sub_department {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.csm_sub_department ;;
    description: "Csm sub department"
  }

  dimension: termination_reason {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.termination_reason ;;
    description: "Technical name indicating termination reason"
  }

  dimension: termination_impact {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.termination_impact ;;
    description: "Impact of termination, primary values are regrettable / non-regrettable"
  }

  dimension: termination_type {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.termination_type ;;
    description: "Type of the termination"
  }

  dimension: termination_description {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.termination_description ;;
    description: "Human-readable termination description"
  }

  dimension: hris_termination_status {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.hris_termination_status ;;
    description: "Status coming from hris termination details table"
  }

  dimension: termination_notice_days {
    type: number
    group_label: "Terminations"
    sql: ${TABLE}.termination_notice_days ;;
    description: "Amount of days for notice before termination"
  }

  dimension: termination_notice_days_group {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.termination_notice_days_group ;;
    description: "Bucket for which the contract's termination notice days fits into"
  }

  dimension: has_termination_details {
    type: yesno
    group_label: "Terminations"
    sql: ${TABLE}.has_termination_details ;;
    description: "Flag indicating if the contract has had a termination initiated"
  }

  dimension: is_termination_addressable {
    type: yesno
    group_label: "Terminations"
    sql: ${TABLE}.is_termination_addressable ;;
    description: "True if the termination is addressable"
  }

  dimension: is_termination_executed {
    type: yesno
    group_label: "Terminations"
    sql: ${TABLE}.is_termination_executed ;;
    description: "Flag indicating if termination has been executed"
  }

  dimension: was_terminated_before_activation {
    type: yesno
    group_label: "Terminations"
    sql: ${TABLE}.was_terminated_before_activation ;;
    description: "Flag indicating if the contract's termination date occurred before its creation/activation date.
    This typically happens when a terminated contract was migrated to Deel HRIS."
  }

  dimension: termination_end_date {
    type: date
    group_label: "Terminations"
    sql: ${TABLE}.termination_end_date ;;
    description: "Actual end date associated with the termination object for the contract"
  }

  dimension: termination_desired_end_date {
    type: date
    group_label: "Terminations"
    sql: ${TABLE}.termination_desired_end_date ;;
    description: "Desired termination date set upon initiation of termination"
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
    description: "When termination flow was created (requested)"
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
    description: "When termination flow was updated "
  }

  dimension: ic_termination_initiated_by_side {
    type: string
    group_label: "Terminations"
    sql: ${TABLE}.ic_termination_initiated_by_side ;;
    description: "CONTRACTOR | CLIENT - side who initiate termination"
  }

  dimension_group: ic_termination_letter_created_at {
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
    sql: ${TABLE}.ic_termination_letter_created_at ;;
    description: "timestamp for the creation of the termination letter"
  }

  dimension_group: ic_termination_letter_signed_at {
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
    sql: ${TABLE}.ic_termination_letter_signed_at ;;
    description: "timestamp for both parties signing the termination letter"
  }

  dimension_group: ic_termination_letter_client_signed_at {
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
    sql: ${TABLE}.ic_termination_letter_client_signed_at ;;
    description: "timestamp for the client signing the termination letter"
  }

  dimension_group: ic_termination_letter_worker_signed_at {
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
    sql: ${TABLE}.ic_termination_letter_worker_signed_at ;;
    description: "timestamp for the worker signing the termination letter"
  }

  dimension: hris_termination_last_date_of_work {
    type: date
    group_label: "Terminations"
    sql: ${TABLE}.hris_termination_last_date_of_work ;;
    description: "date of the last work day"
  }

  dimension_group: hris_termination_client_confirmed_at {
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
    sql: ${TABLE}.hris_termination_client_confirmed_at ;;
    description: "Datetime when client confirmed contract termination. Action = 'CLIENT_CONFIRMED'"
  }

  dimension: msa_type {
    type: string
    group_label: "MSA Data"
    sql: ${TABLE}.msa_type ;;
    description: "Type of MSA (shield_msa, eor_msa, gp_client_agreement, or peo_csa)"
  }

  dimension: msa_admin_dash_link {
    type: string
    group_label: "MSA Data"
    sql: ${TABLE}.msa_admin_dash_link ;;
    description: "URL of MSA contract on Admin."
  }

  dimension_group: msa_effective_date {
    type: time
    group_label: "MSA Data"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.msa_effective_date ;;
    description: "Timestamp when the latest MSA is effective from."
  }

  dimension_group: msa_deel_signed_at {
    type: time
    group_label: "MSA Data"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.msa_deel_signed_at ;;
    description: "Timestamp when MSA was signed by Deel."
  }

  dimension_group: msa_client_signed_at {
    type: time
    group_label: "MSA Data"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.msa_client_signed_at ;;
    description: "Timestamp when the MSA was signed by client."
  }

  dimension_group: msa_created_at {
    type: time
    group_label: "MSA Data"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.msa_created_at ;;
    description: "Timestamp when MSA was created"
  }

  dimension_group: msa_updated_at {
    type: time
    group_label: "MSA Data"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.msa_updated_at ;;
    description: "Timestamp when MSA was last updated"
  }

  dimension: cdd1_status {
    type: string
    group_label: "CDD Screenings"
    sql: ${TABLE}.cdd1_status ;;
    description: "Status of the last cdd1 screening"
  }

  dimension: cdd1_screening_number_per_organization {
    type: number
    group_label: "CDD Screenings"
    sql: ${TABLE}.cdd1_screening_number_per_organization ;;
    description: "Number of screening made per organization"
  }

  dimension: cdd1_date_of_screening {
    type: date
    group_label: "CDD Screenings"
    sql: ${TABLE}.cdd1_date_of_screening ;;
    description: "Date of the screening if organization has at least 1 screening"
  }

  dimension_group: cdd1_created_at {
    type: time
    group_label: "CDD Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cdd1_created_at ;;
    description: "Timestamp of creation of the cdd1 screening"
  }

  dimension_group: cdd1_updated_at {
    type: time
    group_label: "CDD Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cdd1_updated_at ;;
    description: "Timestamp of update of the cdd1 screening"
  }

  dimension: cdd2_status {
    type: string
    group_label: "CDD Screenings"
    sql: ${TABLE}.cdd2_status ;;
    description: "Status of the last cdd1 screening"
  }

  dimension_group: cdd2_created_at {
    type: time
    group_label: "CDD Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cdd2_created_at ;;
    description: "Timestamp of creation of the cdd1 screening"
  }

  dimension_group: cdd2_updated_at {
    type: time
    group_label: "CDD Screenings"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cdd2_updated_at ;;
    description: "Timestamp of update of the cdd1 screening"
  }

  dimension: has_work_visa {
    type: yesno
    group_label: "Visa"
    sql: ${TABLE}.has_work_visa ;;
    description: "Boolean flag to identify if worker has work visa from contract object. Valid for eor and gp contracts."
  }

  dimension: is_visa_sponsored_by_deel {
    type: yesno
    group_label: "Visa"
    sql: ${TABLE}.is_visa_sponsored_by_deel ;;
    description: "Whether or not the visa type is supported by deel"
  }

  dimension: case_type_id {
    type: string
    group_label: "Visa"
    sql: ${TABLE}.case_type_id ;;
    description: "Technical ID of the case type associated with the document. Defines the type of case the document is related to (e.g., work visa, sponsorship, document review)"
  }

  dimension: document_type_id {
    type: string
    group_label: "Visa"
    sql: ${TABLE}.document_type_id ;;
    description: "Technical ID of the visa (mobility) document type, specifying the category or purpose of the document"
  }

  dimension: unique_months_generating_revenue {
    type: number
    group_label: "Contract Revenue"
    sql: ${TABLE}.unique_months_generating_revenue ;;
    description: "Number of unique months the contract generates revenue"
  }

  dimension: avg_monthly_revenue {
    type: string
    group_label: "Contract Revenue"
    sql: ${TABLE}.avg_monthly_revenue ;;
    description: "Average monthly revenue of the contract. Total revenue divided by number of unique months the contract generates revenue"
  }

  dimension: avg_monthly_saas_revenue_last_6_months {
    type: string
    group_label: "Contract Revenue"
    sql: ${TABLE}.avg_monthly_saas_revenue_last_6_months ;;
    description: "Average monthly SaaS revenue of the contract in the last 6 closed months. Total revenue divided by number of unique months the contract generates revenue in the last 6 closed calendar months"
  }

  dimension: total_revenue {
    type: string
    group_label: "Contract Revenue"
    sql: ${TABLE}.total_revenue ;;
    description: "Total revenue generated by the contract."
  }

  dimension: first_revenue_date {
    type: date
    group_label: "Contract Revenue"
    sql: ${TABLE}.first_revenue_date ;;
    description: "Date that the first revenue is recorded for the contract."
  }

  dimension: contract_id_next {
    type: number
    group_label: "Contract Movements"
    sql: ${TABLE}.contract_id_next ;;
    description: "Id of the next contract"
  }

  dimension: contract_type_group_next {
    type: string
    group_label: "Contract Movements"
    sql: ${TABLE}.contract_type_group_next ;;
    description: "Contract type group of the next contract"
  }

  dimension: contract_type_main_next {
    type: string
    group_label: "Contract Movements"
    sql: ${TABLE}.contract_type_main_next ;;
    description: "Contract type main of the next contract"
  }

  dimension: days_to_reactivate {
    type: number
    group_label: "Contract Movements"
    sql: ${TABLE}.days_to_reactivate ;;
    description: "Days between the deactivation of the previous contract and activation of the contract"
  }

  dimension: reactivation_is_within_abs90_days {
    type: yesno
    group_label: "Contract Movements"
    sql: ${TABLE}.reactivation_is_within_abs90_days ;;
    description: "Boolean showing if days between prev contract deactivation and next contract activation is within -90 and 90 days."
  }

  dimension: is_activated_before_reactivation {
    type: yesno
    group_label: "Contract Movements"
    sql: ${TABLE}.is_activated_before_reactivation ;;
    description: "Boolean showing whether the next contract is activated before the deactivation of the previous contract."
  }

  dimension: deactivated_at_next {
    type: date
    group_label: "Contract Movements"
    sql: ${TABLE}.deactivated_at_next ;;
    description: "Timestamp when the next contract is deactivated"
  }

  dimension: activated_at_next {
    type: date
    group_label: "Contract Movements"
    sql: ${TABLE}.activated_at_next ;;
    description: "Timestamp when the next contract is deactivated"
  }

  dimension: is_contract_payable_current_month {
    type: yesno
    group_label: "Contract Core Info"
    sql: ${TABLE}.is_contract_payable_current_month ;;
    description: "Booelan flag for showing whether the contract is payable at this month.
    A contract is payable if it has any invoice issued in a given month (open, pending, processing, paid)."
  }

  dimension: work_statement_payment_policy_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.work_statement_payment_policy_id ;;
    description: "Reference to work_statement_payment_policies table. Shows whether there is an invoicing policy set related to this contract."
  }

  dimension: contract_creator_email {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_creator_email ;;
    description: "The email of the person that created this contract. Could be client or the contractor themselves."
  }

  dimension: contract_price {
    type: number
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_price ;;
    description: "USD Price for this contract shown in the admin platform."
  }

  dimension: contract_price_type {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_price_type ;;
    description: "Type of the contract price applied. (Eg. month/contract)"
  }

  dimension_group: trial_end_at {
    type: time
    group_label: "Contract Core Info"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.trial_end_at ;;
    description: "Contract trial price end date"
  }

  dimension: client_entity {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.client_entity_name ;;
    description: "Client entity that is associated with this contract as shown in the contract page in admin"
  }

  dimension: client_company_name {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.client_company_name ;;
    description: "Client organization that is associated with this contract as shown in the contract page in admin"
  }

  dimension: client_group {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.client_group ;;
    description: "Group of the client assoicated with this contract as shown in the contract page in admin"
  }

  dimension: rate {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.rate ;;
    description: "Payment rate that is tied to this contract in local currency."
  }

  dimension: currency {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.currency ;;
    description: "Payment currency."
  }

  dimension: scale {
    type: string
    group_label: "Payments and Invoices"
    sql: ${TABLE}.scale ;;
    description: "Payment scale that is tied to this contract (eg. monthly)"
  }

  dimension: contract_level_tags {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.contract_level_tags ;;
    description: "Contract level tags related to this contract shown in the contract page in admin platform"
  }

  dimension: organization_level_tags {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.organization_level_tags ;;
    description: "Organization level tags related to this contract shown in the contract page in admin platform"
  }

  dimension: profile_level_tags {
    type: string
    group_label: "Contract Core Info"
    sql: ${TABLE}.profile_level_tags ;;
    description: "Profile level tags related to this contract shown in the contract page in admin platform"
  }

  dimension: worker_name {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.worker_name ;;
    description: "Full name of the worker"
  }

  dimension: sanctions_screening_status {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.sanctions_screening_status ;;
    description: "Sanctions screening status of the contractor that has this contract which is given in the profile page of the contractor."
  }

  dimension: personal_kyc_screening_status {
    type: string
    group_label: "Worker Details"
    sql: ${TABLE}.personal_kyc_screening_status ;;
    description: "Personal kyc screening status of the contractor that has this contract which is given in the profile page of the contractor."
  }

  dimension: has_multiple_signatories {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_multiple_signatories ;;
    description: "Shows true if this contract was required to have and had completed more than 1 client signatory as part of the multiple signatories feature."
  }

  dimension: number_of_client_signatures_completed {
    type: number
    group_label: "Product/Feature activation"
    sql: ${TABLE}.number_of_client_signatures_completed ;;
    description: "Number of different client signatures completed as part of the multiple signatories feature."
  }

  dimension: number_of_external_signers {
    type: number
    group_label: "Product/Feature activation"
    sql: ${TABLE}.number_of_external_signers ;;
    description: "Number of external client completed as part of the multiple signatories feature."
  }

  dimension: days_to_complete_client_signatures {
    type: number
    group_label: "Product/Feature activation"
    sql: ${TABLE}.days_to_complete_client_signatures ;;
    description: "Days to complete client signatores that was requested as part of the multiple signatories feature."
  }

  dimension: has_ai_generated_sow {
    type: yesno
    group_label: "Product/Feature activation"
    sql: ${TABLE}.has_ai_generated_sow ;;
    description: "Shows true if this contract had the scope of work generated by the AI suggestion during contract creation."
  }

  dimension: is_cor_lite {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_cor_lite ;;
    description: "Flag to indicate if the agreement is assigned by Deel. Indicates if the given contract has COR lite."
  }

  dimension: has_worker_filled_shield_qa {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.has_worker_filled_shield_qa ;;
    description: "True if the shield questionnaire assessment is filled by worker."
  }

  dimension: has_client_filled_shield_qa {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.has_client_filled_shield_qa ;;
    description: "True if the shield questionnaire assessment is filled by the client."
  }

  dimension: shield_au_prt_value {
    type: number
    group_label: "COR"
    sql: ${TABLE}.shield_au_prt_value ;;
    description: "Reflect a value of the Payroll taxes if it applicable"
  }

  dimension: shield_au_super_value {
    type: number
    group_label: "COR"
    sql: ${TABLE}.shield_au_super_value ;;
    description: "Reflect a value of the Superannuation taxes if it applicable"
  }

  dimension: is_shield_au_prt_applicable {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_shield_au_prt_applicable ;;
    description: "Reflect that Payroll taxes are applicable to the contract or not"
  }

  dimension: is_shield_au_super_applicable {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_shield_au_super_applicable ;;
    description: "Reflect that Superannuation taxes are applicable to the contract or not"
  }

  dimension: is_cor_deposit_required {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_cor_deposit_required ;;
    description: "Booleans shows whether the cor deposit is required for the fiven contract."
  }

  dimension: cor_deposit_latest_status {
    type: string
    group_label: "COR"
    sql: ${TABLE}.cor_deposit_latest_status ;;
    description: "Latest status of the COR deposit (paid, refunded etc.) for the given contract."
  }

  dimension: cor_total_deposit_amount_usd {
    type: number
    group_label: "COR"
    sql: ${TABLE}.cor_total_deposit_amount_usd ;;
    description: "The total amount of cor deposit for the given contract."
  }

  dimension: is_old_contract_after_upgrade {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_old_contract_after_upgrade ;;
    description: "Boolean showing whether the given contract has been upgraded to COR using contract upgrade flow."
  }

  dimension: is_new_contract_after_upgrade {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_new_contract_after_upgrade ;;
    description: "Boolean showing whether this is the COR contract after contract upgrade."
  }

  dimension: is_old_contract_terminated_after_upgrade {
    type: yesno
    group_label: "COR"
    sql: ${TABLE}.is_old_contract_terminated_after_upgrade ;;
    description: "Boolean showing whether the given contract has been upgraded to COR using contract upgrade flow and terminated due to the upgrade."
  }

  dimension: fee_revenue_last_complete_month {
    type: number
    group_label: "Contract Revenue"
    sql: ${TABLE}.fee_revenue_last_complete_month ;;
    description: "Fee Revenue generated for the last complete month for COR and IC contracts. Revenue streams, Deel Shield Monthly fee (5), Contractor monthly fee (28) and Contractor Monthly Variable Fee (29) are considered."
  }


#}

#################
#--- MEASURES ---#
#################

#{
    measure: count_contracts {
      type: count_distinct
      drill_fields: [detail*]
      description: "Distinct count of contracts"
    }

    measure: count_organizations {
      type: count_distinct
      drill_fields: [detail*]
      description: "Distinct count of organizations"
    }

    measure: count_active_contracts {
      type: count
      filters: [is_active_now: "yes"]
      description: "Count of contracts where is_active_now is true"
      drill_fields: [detail*]
    }

    measure: sum_avg_realized_mrr_last_6_months {
      group_label: "Revenue measures"
      type: sum
      description: "Sum of Avg realized SaaS revenue of past 6 closed months per contract"
      value_format_name: usd_0
      sql: ${avg_monthly_saas_revenue_last_6_months} ;;
      drill_fields: [detail*]
    }

#}

}

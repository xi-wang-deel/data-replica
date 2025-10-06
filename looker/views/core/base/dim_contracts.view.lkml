view: dim_contracts {
  sql_table_name:
   -- if dev -- dev_analytics.core.dim_contracts
   -- if prod -- analytics.core.dim_contracts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'EOR & IC Data Analytics Team' ;;
## Created date:07/05/24;;
## Updated date:07/05/24;;
## Description: 'This view consolidates main data points that exists at Contract granularity.';;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: contract_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.contract_id ;;
      primary_key: yes
      description: "Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables."
    }

    dimension: contract_oid {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.contract_oid ;;
      description: "Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables."
    }

    dimension: eor_contract_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.eor_contract_id ;;
      description: "Primary key for EOR contract.
      An EOR contract is a representation of two distinct contracts: one between the client and Deel, and one between the employee and Deel."
    }

    dimension: eor_employee_contract_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.eor_employee_contract_id ;;
      description: "Contract ID of EOR Employee contract. Can be joined to public.contract where contract_type = 'employee'"
    }

    dimension: eor_employee_contract_oid {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.eor_employee_contract_oid ;;
      description: "Contract ID of EOR Employee contract (the contract between Deel and the employee).
      Can be joined to public.contract where contract_type = 'employee'"
    }

    dimension: hris_profile_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.hris_profile_id ;;
      description: "Reference to profile on hris_profiles table. Most accurate way to identify a single worker."
    }

    dimension: creator_profile_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.creator_profile_id ;;
      description: "Contract creator profile ID. FK to profile table to get the profile that created this contract."
    }

    dimension: worker_profile_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.worker_profile_id ;;
      description: "This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
      For eor contracts, this shows the contractor_profile_id of the corresponding employee contract"
    }

    dimension: worker_user_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.worker_user_id ;;
      description: "The id associated with a user's account which can contain more than a user profile id
      associated with it. This is only used in the back-end of the app"
    }

    dimension: worker_country_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.worker_country_id ;;
      description: "Numeric ID of the worker country"
    }

    dimension: client_profile_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.client_profile_id ;;
      description: "Id that corresponds to the client profile. This is the profile where profile_type = client in profile table. Client profiles are individuals (e.g. HR person) with an organization that have some superior rights in Deel platform."
    }

    dimension: legal_client_profile_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.legal_client_profile_id ;;
      description: "This field shows the legal client responsible for that contract. Eg: legal client of shielded contracts is Alex Bouaziz while
      the client_profile_id shows the real client (the company that the shield contractor is working for)"
    }

    dimension: client_user_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.client_user_id ;;
      description: "The id associated with one of the users' profiles which can only be associated
      with a single user_id. This id is only used in the back-end of the app"
    }

    dimension: client_country_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.client_country_id ;;
      description: "Numeric ID of the client country"
    }

    dimension: client_legal_entity_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.client_legal_entity_id ;;
      description: "This is the legal entity id that the worker is doing the work for.
      Always shows the client LE entity that the contract is associated with for all contract types."
    }

    dimension: contract_owning_legal_entity_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.contract_owning_legal_entity_id ;;
      description: "The legal entity id that the contract is legally tied to.
      Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types."
    }

    dimension: organization_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.organization_id ;;
      description: "Related id to the organization table. Unique identifier of an organization."
    }

    dimension: org_country_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.org_country_id ;;
      description: "Numeric ID of the org country"
    }

    dimension: team_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.team_id ;;
      description: "Id of the team that the worker belongs to. Reference to the team table."
    }

    dimension: eor_team_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.eor_team_id ;;
      description: "EOR Team ID"
    }

    dimension: job_title_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.job_title_id ;;
      description: "Identifier of the Job Title. Note: this does not actually have a 1:1 relationship with job_title."
    }

    dimension: seniority_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.seniority_id ;;
      description: "ID of the seniority level the worker is assigned in the given contract."
    }

    dimension: template_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.template_id ;;
      description: "Unique identifier of contract template used"
    }

    dimension: custom_template_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.custom_template_id ;;
      description: "Id of the custom agreement used to create the contract"
    }

    dimension: termination_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.termination_id ;;
      description: "Unique identifier of the contract termination, if the contract has been terminated or is in the process of termination."
    }

    dimension: termination_reason_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.termination_reason_id ;;
      description: "ID of the termination reason. Doesn't exist for eor contracts."
    }

    dimension: account_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.account_id ;;
      description: "Vitally unique ID for the account"
    }

    dimension: account_owner_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.account_owner_id ;;
      description: "User ID of the account owner, mapping to Salesforce Users"
    }

    dimension: msa_unique_key {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.msa_unique_key ;;
      description: "Unique key consisting of the Contract ID and its corresponding MSA (Master Service Agreement)"
    }

    dimension: msa_contract_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.msa_contract_id ;;
      description: "ID of the MSA contract. Can be joined to stg_deel_public__contract. Not available for EOR MSA's."
    }

    dimension: shield_msa_contract_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.shield_msa_contract_id ;;
      description: "Id of the shield MSA contract. This is the contract complementing the shielded ic contract."
    }

    dimension: msa_document_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.msa_document_id ;;
      description: "Document ID of the MSA contract. Can be joined to stg_deel_public__supporting_legal_documents. Only available for IC (Shield) and EOR MSA's."
    }

    dimension: worker_name_birthdate_id {
      type: string
      group_label: "IDs"
      sql: ${TABLE}.worker_name_birthdate_id ;;
      description: "Generated person identifier based on first and last name and birth date. This can be used to identify the person across different organizations even when the hris_profile_id, user_id, profile_id changes."
    }

    dimension: contract_type {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.contract_type ;;
      description: "Type of contract (payg tasks, time based, etc.) This type includes all types of contracts (agreements, MSAs etc. as well) that exists in contract table."
    }

    dimension: contract_type_group {
      group_label: "Contract Core Info"
      type: string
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
      group_label: "Contract Core Info"
      type: string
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
      group_label: "Contract Core Info"
      type: string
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

    dimension: people_list_status {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.people_list_status ;;
      description: "Is the status that shows up in App People List for each workers status"
    }

    dimension_group: last_status_updated_at {
      group_label: "Contract Core Info"
      type: time
      timeframes: [
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.last_status_updated_at ;;
      description: "Timestamp of last update of contract.status field"
    }

    dimension: is_active_now {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.is_active_now ;;
      description: "Boolean showing whether the contract is currently active or not
      Activity rules:
      https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
    }

    dimension: admin_dash_link {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.admin_dash_link ;;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
      description: "Contract admin dashboard link"
    }

    dimension: name {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.name ;;
      description: "Name given to this contract, sometimes can be the name of the worker."
      required_access_grants: [can_access_pii_data]
    }

    dimension: job_title_name {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.job_title_name ;;
      description: "Name of the job title that the worker is hired for within this contract."
    }

    dimension: job_title_group {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.job_title_group ;;
      description: "Includes grouped job title from the steps in salary insights pipeline. Null in many cases"
    }

    dimension: seniority_name {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.seniority_name ;;
      description: "Job seniority name"
    }

    dimension: seniority_level {
      group_label: "Contract Core Info"
      type: number
      sql: ${TABLE}.seniority_level ;;
      description: "Job seniority level"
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

    dimension: state {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.contract_state ;;
      description: "State where the contract is legally based (employment country).
      This information is collected only for some countries like US or CA etc."
    }

    dimension: country {
      group_label: "Contract Core Info"
      map_layer_name: countries
      type: string
      sql: ${TABLE}.contract_country ;;
      description: "Country where the contract is legally based (employment country).
      IC contracts will show tax residency country as a proxy as they don't have this concept."
    }

    dimension: contract_owning_legal_entity_country {
      group_label: "Contract Core Info"
      map_layer_name: countries
      type: string
      sql: ${TABLE}.contract_owning_legal_entity_country ;;
      description: "Country of the legal entity that the contract is legally tied to.
      Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types."
    }

    dimension: client_legal_entity_country {
      group_label: "Contract Core Info"
      map_layer_name: countries
      type: string
      sql: ${TABLE}.client_legal_entity_country ;;
      description: "Country of the legal entity that the worker is doing the work for.
      Always shows the client LE entity that the contract is associated with for all contract types."
    }

    dimension: employment_country {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.employment_country ;;
      description: "Country of the employment of the contract. Only valid for eors."
    }

    dimension: timezone {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.timezone ;;
      description: "Contract timezone"
    }

    dimension: who_reports {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.who_reports ;;
      description: "Flag to identify who is allowed to submit work"
    }

    dimension: note {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.note ;;
      description: "Note attached to contract"
    }

    dimension: description {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.description ;;
      description: "Contract description"
    }

    dimension: pdf {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.pdf ;;
      description: "Contract PDF"
    }

    dimension: current_tags {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.current_tags::text ;;
      description: "Name from the tags object"
    }

    dimension: hiring_objective {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.hiring_objective ;;
      description: "Reason for hiring the given IC or EOR contract. Applies to IC and EOR only."
    }

    dimension: hiring_objective_details {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.hiring_objective_details ;;
      description: "Extended details on the reason for hiring the given IC or EOR contract (nullable field). Applies to IC and EOR only."
    }

    dimension: i9_sections_1_status {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.i9_sections_1_status ;;
      description: "I9 section 1 status"
      html:
        {% if value == 'approved' %}
          <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
        {% else %}
          <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
        {% endif %} ;;
    }

    dimension: i9_sections_2_status {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.i9_sections_2_status ;;
      description: "I9 section 2 status"
      html:
        {% if value == 'approved' %}
          <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
        {% else %}
          <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
        {% endif %} ;;
    }

    dimension: national_register_number {
      group_label: "Contract Core Info"
      type: string
      sql: ${TABLE}.national_register_number ;;
      description: "Worker national ID number"
      required_access_grants: [can_access_pii_data]
    }

    dimension: was_in_mass_upload {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.was_in_mass_upload ;;
      description: "True if the contract was created using the mass upload tool from the add people page"
    }

    dimension: has_required_docs {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.has_required_docs ;;
      description: "Shows whether the contract has required documents"
    }

    dimension: is_latest_contract_for_worker {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.is_latest_contract_for_worker ;;
      description: "Boolean flag (true/false) to identify if contract is latest contract"
    }

    dimension: is_usp_embedded_contract {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.is_usp_embedded_contract ;;
      description: "TRUE for US Payroll (USP) contracts, also called Embedded Payroll. USP is not a type of contract in itself, it is a global payroll contract, but with specificities of the payroll process    "
    }

    dimension: is_created_through_contract_transition_flow {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.is_created_through_contract_transition_flow ;;
      description: "Shows true if the given contract was initiated using the contract transition feature."
    }

    dimension: is_contract_created_via_deel_talent {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.is_contract_created_via_deel_talent ;;
      description: "Flag indicating if the given contract is created for the candidate sourced through the Deel Talent (vms) flow."
    }

    dimension: is_initiating_contract_of_transition_flow {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.is_initiating_contract_of_transition_flow ;;
      description: "Shows true if the given contract was the old contract initiating a transition to different contract type using the contract transition feature."
    }

    dimension: is_likely_fake_contract {
      group_label: "Contract Core Info"
      type: yesno
      sql: ${TABLE}.is_likely_fake_contract ;;
      description: "Flag indicating if contract is probably fake based on having hit one of the hard-coded rules (i.e. containing at least one of the substrings 'test', 'TBD', 'TBC', 'sample', 'example', 'fake') or based on whether the contract has been flagged as fake upon manual review."
    }

    dimension: rank_of_contract {
      type: string
      group_label: "Contract Core Info"
      sql: ${TABLE}.rank_of_contract ;;
      description: "Rank of contracts per worker_name_birthdate_id based on the activation date of the contracts."
    }

    dimension_group: created_at {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        time,
        date,
        week,
        month,
        quarter,
        week_of_year,
        year,
        day_of_month
      ]
      sql: ${TABLE}.created_at ;;
      description: "Contract creation timestamp"
    }

    dimension: created_date_category {
      group_label: "Contract Main Milestones"
      type: string
      sql: ${TABLE}.created_date_category ;;
      description: "Category for contract creation date (created in the last 30 days or +30 days ago)"
    }

    dimension: first_sign {
      group_label: "Contract Main Milestones"
      type: string
      sql: ${TABLE}.first_sign ;;
      description: "First party to sign contract (client/contractor)"
    }

    dimension: time_to_countersign {
      group_label: "Contract Main Milestones"
      type: number
      sql: ${TABLE}.time_to_countersign ;;
      description: "Time for EOR (usually Deel) to countersign Employment Agreement (EA)"
    }

    dimension_group: activated_at {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        time,
        date,
        week,
        month,
        quarter,
        week_of_year,
        year
      ]
      sql: ${TABLE}.activated_at ;;
      description: "Date when the contract got activated. Activity is defined by each product vertical for each contract type and can vary depending on the contract type concerned. Activity rules:
      https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
    }

    dimension_group: deactivated_at {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.deactivated_at ;;
      description: "Date when the contract got deactivated. Deactivation is defined by each product vertical for each contract type and can vary depending on the contract type concerned. Activity rules:
      https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
    }

    dimension: start_date {
      group_label: "Contract Main Milestones"
      type: date
      sql: ${TABLE}.start_date ;;
      description: "Date when the employment starts"
    }

    dimension_group: effective {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.effective_date ;;
      description: "Date when contract becomes effective (start date)"
    }

    dimension: days_to_effective_bucket {
      group_label: "Contract Main Milestones"
      type: string
      sql: ${TABLE}.days_to_effective_bucket ;;
      description: "Distribution bucket for days until contract start date"
    }

    dimension: days_to_effective {
      group_label: "Contract Main Milestones"
      type: number
      sql: ${TABLE}.days_to_effective ;;
      description: "Distribution bucket for days until contract start date"
    }

    dimension_group: expected_end {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        date,
        week,
        week_of_year,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.expected_end_date ;;
      description: "Date when the employment is expected to end"
    }

    dimension_group: actual_end {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        date,
        week,
        week_of_year,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.actual_end_date ;;
      description: "Date when the employment ends"
    }

    dimension_group: end {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        date,
        week,
        week_of_year,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.end_date ;;
      description: "Date when the employment ends. In case of missing the end date, the expected end date will be stored"
    }

    dimension_group: updated_at {
      group_label: "Contract Main Milestones"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.updated_at ;;
      description: "The timestamp when an information in Contract table for the given contract is updated."
    }

    dimension: ic_is_main_income {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.ic_is_main_income ;;
      description: "Boolean flag to identify if contract is main income of contractor."
    }

    dimension: ic_special_clause {
      group_label: "Contract IC specific info"
      type: string
      sql: ${TABLE}.ic_special_clause ;;
      description: "Special Clauses description for ic contracts (if any)"
    }

    dimension: ic_attachment {
      group_label: "Contract IC specific info"
      type: string
      sql: ${TABLE}.ic_attachment ;;
      description: "Contract attachments for ic contracts"
    }

    dimension: ic_withholding_tax_percentage {
      group_label: "Contract IC specific info"
      type: number
      sql: ${TABLE}.ic_withholding_tax_percentage ;;
      description: "Withholding tax rate for the contract"
    }

    dimension: ic_is_w9_tax_form_required {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.ic_is_w9_tax_form_required ;;
      description: "Boolean flag to identify if w9 tax form is required"
    }

    dimension: ic_has_w9_tax_form_uploaded {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.ic_has_w9_tax_form_uploaded ;;
      description: "Boolean flag to identify if w9 tax form is uploaded"
    }

    dimension: ic_has_misclassification_signal {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.ic_has_misclassification_signal ;;
      description: "Boolean flag to identify if contract has a missclassification signal"
    }

    dimension_group: ic_latest_misclassification_signal_created_at {
      group_label: "Contract IC specific info"
      type: time
      timeframes: [
        time,
        date
      ]
      sql: ${TABLE}.ic_latest_misclassification_signal_created_at ;;
      description: "Timestamp of when the misclassifcation signal was created"
    }

    dimension: ic_is_paid_outside_of_deel {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.ic_is_paid_outside_of_deel ;;
      description: "Boolean flag to indicate that contractor is paid through external payment provider"
    }

    dimension: ic_is_used_in_line_item_approval_framework {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.ic_is_used_in_line_item_approval_framework ;;
      description: "Shows true if the given contract had line items that is using the new approval framework."
    }

    dimension: is_abandoned_ic_contract {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.is_abandoned_ic_contract ;;
      description: "Returns true if it has been more than 4 months since last invoice submission for that ic contract."
    }

    dimension: is_contract_payable_current_month {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.is_contract_payable_current_month ;;
      description: "Booelan flag for showing whether the contract is payable at this month.
      A contract is payable if it has any invoice issued in a given month (open, pending, processing, paid)."
    }

    dimension: ic_is_multirate_active {
      group_label: "Contract IC specific info"
      type: yesno
      sql: ${TABLE}.ic_is_multirate_active ;;
      description: "Flag indicating if the ic contract has a multi rate nature active at the moment"
    }

    dimension_group: shield_sow_client_signed_at {
      group_label: "Contract COR specific info"
      type: time
      timeframes: [
        time,
        date,
        week,
        month,
        quarter,
        year,
        day_of_month
      ]
      sql: ${TABLE}.shield_sow_client_signed_at ;;
      description: "The timestamp that the client signed the shield sow."
    }

    dimension: ic_has_health_insurance {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.ic_has_health_insurance ;;
      description: "Shows true if the contract has ic health insurance attached to it."
    }

    dimension: eor_employee_contract_admin_dash_link {
      group_label: "Contract EOR specific info"
      type: string
      sql: ${TABLE}.eor_employee_contract_admin_dash_link ;;
      description: "Link to admin platform for EOR Employee contract."
    }

    dimension: eor_country_specific_check_items_done {
      group_label: "Contract EOR specific info"
      type: yesno
      sql: ${TABLE}.eor_country_specific_check_items_done ;;
      description: "Boolean flag to identify if contract has completed country specific items"
    }

    dimension: eor_signature_on_sow {
      group_label: "Contract EOR specific info"
      type: string
      sql: ${TABLE}.eor_signature_on_sow ;;
      description: "Signature of EOR (usually Deel) on Statement of Work (SOW)"
    }

    dimension: eor_has_work_visa {
      group_label: "Contract EOR specific info"
      type: yesno
      sql: ${TABLE}.eor_has_work_visa ;;
      description: "Boolean flag to identify if worker has work visa from contract object. Valid for eor and gp contracts."
    }

    dimension: eor_start_date_buffer {
      group_label: "Contract EOR specific info"
      type: number
      sql: ${TABLE}.eor_start_date_buffer ;;
      description: "Country-scoped buffer for start date of eor employee. This is the number of days added to the start date of the employee to account for additional necessary processes like visa approval."
    }

    dimension: eor_probation_period {
      group_label: "Contract EOR specific info"
      type: number
      sql: ${TABLE}.eor_probation_period ;;
      description: "Flag indicating if there is a probation period"
    }

    dimension: time_to_countersign_eor_ea {
      group_label: "Contract EOR specific info"
      type: number
      sql: ${TABLE}.time_to_countersign_eor_ea ;;
      description: "Time for EOR (usually Deel) to countersign Employment Agreement (EA)"
    }

    dimension_group: eor_signed_sow_at {
      group_label: "Contract EOR specific info"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.eor_signed_sow_at ;;
      description: "Timestamp when EOR (usually Deel) signed Statement of Work (SOW)"
    }

    dimension_group: eor_signed_ea_at {
      group_label: "Contract EOR specific info"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.eor_signed_ea_at ;;
      description: "Timestamp when EOR (usually Deel) signed Employment Agreement (EA)"
    }

    dimension: eor_expected_pay_date {
      group_label: "Contract EOR specific info"
      type: date
      sql: ${TABLE}.eor_expected_pay_date ;;
      description: "Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records"
    }

    dimension_group: eor_employee_additional_information_reviewed_at {
      group_label: "Contract EOR specific info"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.eor_employee_additional_information_reviewed_at ;;
      description: "Date when additional information added to the contract was reviewed. Valid for eor contracts."
    }

    dimension: is_shielded {
      group_label: "Contract COR specific info"
      type: yesno
      sql: ${TABLE}.is_shielded ;;
      description: "Boolean flag to identify if contract is shielded"
    }

    dimension: ic_is_premium_active {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.ic_is_premium_active ;;
      description: "Boolean flag to identify if the contract has active premium at the moment. Only ic contracts can have premium."
    }

    dimension: has_background_check {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_background_check ;;
      description: "True if the contract is associated with a background check"
    }

    dimension: has_benefits {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_benefits ;;
      description: "Boolean flag to identify contacts with benefits"
    }

    dimension: has_mobility_management_fee_subscription {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_mobility_management_fee_subscription ;;
      description: "Indicates if a contract has a subscription in mobility.subscriptions"
    }

    dimension: has_immigration_revenue {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_immigration_revenue ;;
      description: "The has_immigration_revenue field is a boolean that indicates whether a contract has generated immigration-related revenue, based on its presence in the int_mobility_revenues model."
    }

    dimension: has_nda_active {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_nda_active ;;
      description: "Shows whether there is any ndas active related to this contract"
    }

    dimension: has_dpa_active {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_dpa_active ;;
      description: "Shows whether there is any dpa active related to this contract"
    }

    dimension: has_hofy_active {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_hofy_active ;;
      description: "Shows whether there is any hofy equipment active related to this contract"
    }

    dimension: has_provided_equipment_active {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_provided_equipment_active ;;
      description: "Shows whether there is any active provided equipment related to this contract"
    }

    dimension: has_travel_insurance_active {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_travel_insurance_active ;;
      description: "Shows whether there is any travel_insurance active related to this contract"
    }

    dimension: has_wework_active {
      group_label: "Contract Addons/Features"
      type: yesno
      sql: ${TABLE}.has_coworking_accesses_active ;;
      description: "Shows whether there is any wework access active related to this contract"
    }

    dimension: compensation_currency {
      group_label: "Employment Terms"
      type: string
      sql: ${TABLE}.compensation_currency ;;
      description: "Currency chosen during contract creation for the term of employment to receive the money."
    }

    dimension: compensation_scale {
      group_label: "Employment Terms"
      type: string
      sql: ${TABLE}.compensation_scale ;;
      description: "Frequency (Hourly / Daily / Monthly / Etc.) in which worker gets paid. Null for EOR Employees."
    }

    dimension: compensation_rate {
      group_label: "Employment Terms"
      type: number
      sql: ${TABLE}.compensation_rate ;;
      description: "Raw compensation amount, not necessarily scaled to annual. Null for EOR Employees."
    }

    dimension: compensation_rate_usd {
      group_label: "Employment Terms"
      type: number
      sql: ${TABLE}.compensation_rate_usd ;;
      description: "The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)"
    }

    dimension: annualized_compensation_estimated {
      group_label: "Employment Terms"
      type: number
      sql: ${TABLE}.annualized_compensation_estimated ;;
      description: "Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
    }

    dimension: annualized_compensation_estimated_usd {
      group_label: "Employment Terms"
      type: number
      sql: ${TABLE}.annualized_compensation_estimated_usd ;;
      description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale          "
    }

  dimension: annualized_earnings {
    group_label: "Employment Terms"
    type: number
    sql: ${TABLE}.annualized_earnings ;;
    description: "It is the annualized amount, in local currency, for the contract's earnings based in the paid invoices
for the last three months from the last paid invoice."
  }

  dimension: annualized_earnings_usd {
    group_label: "Employment Terms"
    type: number
    sql: ${TABLE}.annualized_earnings_usd ;;
    description: "It is the annualized amount, in USD, for the contract's earnings based in the paid invoices
for the last three months from the last paid invoice. The field is pulled from invoice model already in USD (amount_usd)"
  }

    dimension: is_hourly_compensation {
      group_label: "Employment Terms"
      type: yesno
      sql: ${TABLE}.is_hourly_compensation ;;
      description: "Flag indicating if compensation_scale is hourly. Null for EOR Employees."
    }

    dimension: compensation_effective_date {
      group_label: "Employment Terms"
      type: date
      sql: ${TABLE}.compensation_effective_date ;;
      description: "The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts."
    }

    dimension: payment_cycle_scale {
      group_label: "Payments and Invoices"
      type: string
      sql: ${TABLE}.payment_cycle_scale ;;
      description: "Payment cycle scale of the contract (one of monthly, weekly, biweekly, semimonthly)."
    }

    dimension: payment_cycle_status {
      group_label: "Payments and Invoices"
      type: string
      sql: ${TABLE}.payment_cycle_status ;;
      description: "The status of payment cycle for EOR and IC contracts and the status of payment request for GP worker contracts"
    }

    dimension: paid_work_last_complete_month_amount_usd {
      group_label: "Payments and Invoices"
      type: number
      sql: ${TABLE}.paid_work_last_complete_month_amount_usd ;;
      value_format_name: decimal_2
      description: "Total amount, in USD, paid in the last completed month for each contract. Last completed month will be the month before the month for the current date"
    }

    dimension: has_pending_ws {
      group_label: "Payments and Invoices"
      type: yesno
      sql: ${TABLE}.has_pending_ws ;;
      description: "Boolean flag to identify if the contract has pending work statement."
    }

    dimension: has_work_submitted_payg {
      group_label: "Payments and Invoices"
      type: yesno
      sql: ${TABLE}.has_work_submitted_payg ;;
      description: "Indicates if a payg contract has work submitted during current month. Criteria:
      status not in ('new', 'not_payable', 'declined') and type not in ('deduction', 'time_off')"
    }

    dimension: new_or_renewal_payment {
      group_label: "Payments and Invoices"
      type: string
      sql: ${TABLE}.new_or_renewal_payment ;;
      description: "Shows the status of the payment, whether it is a new or a renewal."
    }

    dimension_group: first_payment_at {
      group_label: "Payments and Invoices"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month,
        quarter,
        year,
        month_name
      ]
      sql: ${TABLE}.first_payment_at ;;
      description: "Contract's first payment date"
    }

    dimension_group: last_payment_at {
      group_label: "Payments and Invoices"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.last_payment_at ;;
      description: "Last payment date for the contract"
    }

    dimension_group: next_payment_due_at {
      group_label: "Payments and Invoices"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.next_payment_due_at ;;
      description: "Contract's next payment due date"
    }

    dimension: latest_hourly_report_type {
      group_label: "Payments and Invoices"
      type: string
      sql: ${TABLE}.latest_hourly_report_type ;;
      description: "Type of the last line item from hourly report table"
    }

    dimension: latest_hourly_report_status {
      group_label: "Payments and Invoices"
      type: string
      sql: ${TABLE}.latest_hourly_report_status ;;
      description: "Status of the last line item from hourly report table"
    }

    dimension_group: latest_hourly_report_reported_at {
      group_label: "Payments and Invoices"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.latest_hourly_report_reported_at ;;
      description: "When the last line item was reported in hourly report table"
    }

    dimension: is_salary_insight_match {
      group_label: "Payments and Invoices"
      type: yesno
      sql: ${TABLE}.is_salary_insight_match ;;
      description: "Boolean flag to identify if contract is match for salary insights product"
    }

    dimension: confidence {
      group_label: "Payments and Invoices"
      type: string
      sql: ${TABLE}.confidence ;;
      description: "Confidence level from salaryinsights table"
    }

    dimension: worker_profile_type {
      group_label: "Worker Fields"
      type: string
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

    dimension: worker_name {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_name ;;
      description: "Generated full name of the worker"
      required_access_grants: [can_access_pii_data]
    }

    dimension: worker_first_name {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_first_name ;;
      description: "First name of the worker"
      required_access_grants: [can_access_pii_data]
    }

    dimension: worker_last_name {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_last_name ;;
      description: "Last name/ surname / family name of the worker"
      required_access_grants: [can_access_pii_data]
    }

    dimension: worker_email {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_email ;;
      description: "Worker's Email Address"
      required_access_grants: [can_access_pii_data]
    }

    dimension: worker_country {
      group_label: "Worker Fields"
      type: string
      map_layer_name: countries
      sql: ${TABLE}.worker_country ;;
      description: "2 letter worker country code"
    }

    dimension: worker_country_full_name {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_country_full_name ;;
      description: "Full name of the worker country"
    }

    dimension: worker_country_common_name {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_country_common_name ;;
      description: "Common name of the worker country"
    }

    dimension: worker_country_deel_region {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_country_deel_region ;;
      description: "Region the worker country is in, as defined by the RevOps team"
    }

    dimension: worker_country_sub_region {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_country_sub_region ;;
      description: "Sub-region the worker country is in, as defined by the RevOps team"
    }

    dimension: worker_country_official_name {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_country_official_name ;;
      description: "Official name of the worker country"
    }

    dimension: worker_citizen_country {
      group_label: "Worker Fields"
      type: string
      map_layer_name: countries
      sql: ${TABLE}.worker_citizen_country ;;
      description: "Country of citizenship. If worker has multiple nationalities, then just one of them is displayed here"
    }

    dimension: worker_residential_country {
      group_label: "Worker Fields"
      type: string
      map_layer_name: countries
      sql: ${TABLE}.worker_residential_country ;;
      description: "The main address worker resides."
    }

    dimension: worker_tax_residence_country {
      group_label: "Worker Fields"
      type: string
      map_layer_name: countries
      sql: ${TABLE}.worker_tax_residence_country ;;
      description: "Tax residency country of the worker. This can sometimes be different than contract_country for edge cases. Only 1 tax residency country is asked on platform"
    }

    dimension: worker_legal_company_name {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_legal_company_name ;;
      description: "Worker legal company name"
    }

    dimension: worker_company_country {
      group_label: "Worker Fields"
      type: string
      map_layer_name: countries
      sql: ${TABLE}.worker_company_country ;;
      description: "Worker company country"
    }

    dimension: worker_domain {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_domain ;;
      description: "The domain of the worker email"
    }

    dimension: worker_job_title {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_job_title ;;
      description: "Worker job title"
    }

    dimension: worker_kyc {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_kyc ;;
      description: "KYC of the worker"
    }

    dimension: is_worker_invited {
      group_label: "Worker Fields"
      type: yesno
      sql: ${TABLE}.is_worker_invited ;;
      description: "Boolean flag to identify if contractor invitation has been sent"
    }

    dimension: invited_worker_email {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.invited_worker_email ;;
      description: "Worker email when sending invitation"
      required_access_grants: [can_access_pii_data]
    }

    dimension_group: ic_contractor_invited_at {
      group_label: "Worker Fields"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.invitation_date ;;
      description: "Timestamp of the last invitation sent by the creator of the contract (client) to the other signing party (contractor)"
    }

    dimension: worker_signature {
      group_label: "Worker Fields"
      type: string
      sql: ${TABLE}.worker_signature ;;
      description: "Signature of the worker."
      required_access_grants: [can_access_pii_data]
    }

    dimension_group: worker_signed_at {
      group_label: "Worker Fields"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month,
        quarter
      ]
      sql: ${TABLE}.worker_signed_at ;;
      description: "Date when the worker signed the contract."
    }

    dimension_group: worker_created_at {
      group_label: "Worker Fields"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.worker_created_at ;;
      description: "Timestamp when the profile record is created"
    }

    dimension_group: worker_email_onboarded_at {
      group_label: "Worker Fields"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.worker_email_onboarded_at ;;
      description: "Date when an email started to use the platform or was deemed Onboarded"
    }

    dimension_group: worker_last_login_at {
      group_label: "Worker Fields"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.worker_last_login_at ;;
      description: "Timestamp of last login attempt of the worker. This doesn't cover the mobile logins where users select trust this device option as this is not recognized as new login."
    }

    dimension: client_profile_type {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_profile_type ;;
      description: "The type of profile, e.g. client, contractor, direct_employee etc."
    }

    dimension: client_name {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_name ;;
      description: "Generated full name"
    }

    dimension: client_email {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_email ;;
      description: "Email address (not being used anymore)"
    }

    dimension: client_country {
      group_label: "Client Fields"
      type: string
      map_layer_name: countries
      sql: ${TABLE}.client_country ;;
      description: "2 letter client country code"
    }

    dimension: client_country_full_name {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_country_full_name ;;
      description: "Full name of the client country"
    }

    dimension: client_deel_region {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_deel_region ;;
      description: "Region the client country is in, as defined by the RevOps team"
    }

    dimension: client_sub_region {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_sub_region ;;
      description: "Sub-region the client country is in, as defined by the RevOps team"
    }

    dimension: client_legal_company_name {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_legal_company_name ;;
      description: ""
    }

    dimension: client_company_country {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_company_country ;;
      description: "Company of the client profile"
    }

    dimension: client_domain {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_domain ;;
      description: "Domain of the profile"
    }

    dimension: client_job_title {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_job_title ;;
      description: "Job title of the client"
    }

    dimension: client_kyc {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_kyc ;;
      description: "Client KYC"
    }

    dimension: client_signature {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.client_signature ;;
      description: "Client (profile_type = client) signature"
    }

    dimension: eor_signature_on_ea {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.eor_signature_on_ea ;;
      description: "Signature of EOR (usually Deel) on Employment Agreement (EA)"
    }

    dimension_group: client_signed_at {
      group_label: "Client Fields"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.client_signed_at ;;
      description: "Date when the client (profile_type = client) signed the contract."
    }

    dimension_group: ic_client_invited_at {
      group_label: "Client Fields"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.ic_client_invited_at ;;
      description: "Timestamp of the last invitation sent by the creator of the contract (contractor) to the other signing party (client)"
    }

    dimension: invited_client_email {
      group_label: "Client Fields"
      type: string
      sql: ${TABLE}.invited_client_email ;;
      description: "Client email (profile = client) when sending invitation"
    }

    dimension_group: client_created_at {
      group_label: "Client Fields"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.client_created_at ;;
      description: "Timestamp when the profile record is created"
    }

    dimension_group: client_email_onboarded_at {
      group_label: "Client Fields"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.client_email_onboarded_at ;;
      description: "Date when an email started to use the platform or was deemed Onboarded"
    }

    dimension_group: client_last_login_at {
      group_label: "Client Fields"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.client_last_login_at ;;
      description: "Timestamp of last login attempt of the worker. This doesn't cover the mobile logins where users select trust this device option as this is not recognized as new login."
    }

    dimension: company_name {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.company_name ;;
      description: "The name of the organization when registering on Deel platform"
    }

    dimension: legal_company_name_clean {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.legal_company_name_clean ;;
      description: "Clean legal name of an organization"
    }

    dimension: company_size_segment {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.company_size_segment ;;
      description: "Company size segment from salesforce"
    }

    dimension: company_segment {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.company_segment ;;
      description: "Company segment from salesforce"
    }

    dimension: industry {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.industry ;;
      description: "The industry the account's company is in"
    }

    dimension: legal_entity_country_code {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.legal_entity_country_code ;;
      description: "Country code of the legal entity of the organization with the most active contracts"
    }

    dimension: organization_country_code {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.organization_country_code ;;
      description: "2 letter billing org country code"
    }

    dimension: org_country_full_name {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.org_country_full_name ;;
      description: "Common name of the billing organization country"
    }

    dimension: org_country_common_name {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.org_country_common_name ;;
      description: "Common name of the billing organization country"
    }

    dimension: org_country_official_name {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.org_country_official_name ;;
      description: "Official name of the billing organization country"
    }

    dimension: org_country_deel_region {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.org_country_deel_region ;;
      description: "Region the billing organization country is in, as defined by the RevOps team"
    }

    dimension: org_country_sub_region {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.org_country_sub_region ;;
      description: "Sub-region the billing organization country is in, as defined by the RevOps team"
    }

    dimension: has_paygroup_tag {
      group_label: "Organizations"
      type: string
      sql: ${TABLE}.has_paygroup_tag ;;
      description: "Boolean, whether the organization has pay group customer tag in the admin platform."
    }

    dimension: org_first_payment_date {
      group_label: "Organizations"
      type: date
      sql: ${TABLE}.org_first_payment_date ;;
      description: "Date of first payment made by the organization"
    }

    dimension_group: deel_hr_access_status_changed_at {
      group_label: "Organizations"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.deel_hr_access_status_changed_at ;;
      description: "When the organization most recently gained or lost access to HRIS features. Related to hrisEnabled field."
    }

    dimension: time_from_client_entity_to_contract_creation_days {
      group_label: "Organizations"
      type: number
      sql: ${TABLE}.time_from_client_entity_to_contract_creation_days ;;
      description: "Days between the creation of the organizations's legal entity and the creation of the contract"
    }

    dimension: account_name {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.account_name ;;
      description: "Name of an account in Salesforce"
    }

    dimension: account_csm_segment {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.account_csm_segment ;;
      description: "CS Client Segmentation of an account, based on a mix of metrics like customer size and revenue contribution.
      [Documentation Link](https://docs.google.com/document/d/1IZM-KdvNQ5WAGhFrg5xirB8bMD7SW3SeJZ70tKwoXXE/edit#heading=h.suzd1yj36vjt)"
    }

    dimension: cs_customer_tier {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.cs_customer_tier ;;
      description: "Tier value captured in the sfdc.CS_Customer_Tier__c field"
    }

    dimension: account_owner_name {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.account_owner_name ;;
      description: "Name of the account owner"
    }

    dimension: is_account_owner_active {
      group_label: "Salesforce Fields"
      type: yesno
      sql: ${TABLE}.is_account_owner_active ;;
      description: "True if the account owner is active atm"
    }

    dimension: account_owner_products {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.account_owner_products ;;
      description: "Products of account owner"
    }

    dimension: account_owner_manager_id {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.account_owner_manager_id ;;
      description: "Id of the manager of the account owner"
    }

    dimension: account_owner_manager_name {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.account_owner_manager_name ;;
      description: "Manager name of the account owner"
    }

    dimension: csm_name {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_name ;;
      description: "Csm name"
    }

    dimension: csm_email {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_email ;;
      description: "Csm email"
    }

    dimension: csm_region {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_region ;;
      description: "Csm region"
    }

    dimension: csm_manager_name {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_manager_name ;;
      description: "Csm's manager name"
    }

    dimension: csm_manager_email {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_manager_email ;;
      description: "Csm's manager email"
    }

    dimension: csm_senior_manager_name {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_senior_manager_name ;;
      description: "Csm's senior manager name"
    }

    dimension: csm_senior_manager_email {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_senior_manager_email ;;
      description: "Csm's senior manager email"
    }

    dimension: csm_segment {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_segment ;;
      description: "Csm segment"
    }

    dimension: csm_title {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_title ;;
      description: "Csm title"
    }

    dimension: csm_sub_department {
      group_label: "Salesforce Fields"
      type: string
      sql: ${TABLE}.csm_sub_department ;;
      description: "Csm sub department"
    }

    dimension: termination_reason {
      group_label: "Terminations"
      type: string
      sql: ${TABLE}.termination_reason ;;
      description: "Technical name indicating termination reason"
    }

    dimension: termination_type {
      group_label: "Terminations"
      type: string
      sql: ${TABLE}.termination_type ;;
      description: "Type of the termination"
    }

    dimension: termination_description {
      group_label: "Terminations"
      type: string
      sql: ${TABLE}.termination_description ;;
      description: "Human-readable termination description"
    }

    dimension: hris_termination_status {
      group_label: "Terminations"
      type: string
      sql: ${TABLE}.hris_termination_status ;;
      description: "Status coming from hris termination details table"
    }

    dimension: termination_notice_days_group {
      group_label: "Terminations"
      type: string
      sql: ${TABLE}.termination_notice_days_group ;;
      description: "Bucket for which the contract's termination notice days fits into"
    }

    dimension: termination_notice_days {
      group_label: "Terminations"
      type: number
      sql: ${TABLE}.termination_notice_days ;;
      description: "Amount of days for notice before termination"
    }

    dimension: has_termination_details {
      group_label: "Terminations"
      type: yesno
      sql: ${TABLE}.has_termination_details ;;
      description: "Flag indicating if the contract has had a termination initiated"
    }

    dimension: is_terminated_via_ui_worker_termination_flow {
      group_label: "Terminations"
      type: yesno
      sql: ${TABLE}.is_terminated_via_ui_worker_termination_flow ;;
      description: "Flag indicating if the contract termination was initiated via the Worker Termination UI Flow"
    }

    dimension: is_termination_addressable {
      group_label: "Terminations"
      type: yesno
      sql: ${TABLE}.is_termination_addressable ;;
      description: "True if the termination is addressable"
    }

    dimension: is_termination_executed {
      group_label: "Terminations"
      type: yesno
      sql: ${TABLE}.is_termination_executed ;;
      description: "Flag indicating if termination has been executed"
    }

    dimension_group: termination_end_date {
      group_label: "Terminations"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.termination_end_date ;;
      description: "Actual end date associated with the termination object for the contract"
    }

    dimension_group: termination_desired_end_date {
      group_label: "Terminations"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.termination_desired_end_date ;;
      description: "Desired termination date set upon initiation of termination"
    }

    dimension_group: termination_created_at {
      group_label: "Terminations"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.termination_created_at ;;
      description: "When termination flow was created (requested)"
    }

    dimension_group: termination_updated_at {
      group_label: "Terminations"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.termination_updated_at ;;
      description: "When termination flow was updated "
    }

    dimension: ic_termination_initiated_by_side {
      group_label: "Terminations"
      type: string
      sql: ${TABLE}.ic_termination_initiated_by_side ;;
      description: "CONTRACTOR | CLIENT - side who initiate termination"
    }

    dimension_group: ic_termination_letter_created_at {
      group_label: "Terminations"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.ic_termination_letter_created_at ;;
      description: "timestamp for the creation of the termination letter"
    }

    dimension_group: ic_termination_letter_signed_at {
      group_label: "Terminations"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.ic_termination_letter_signed_at ;;
      description: "timestamp for both parties signing the termination letter"
    }

    dimension_group: ic_termination_letter_client_signed_at {
      group_label: "Terminations"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.ic_termination_letter_client_signed_at ;;
      description: "timestamp for the client signing the termination letter"
    }

    dimension_group: ic_termination_letter_worker_signed_at {
      group_label: "Terminations"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.ic_termination_letter_worker_signed_at ;;
      description: "timestamp for the worker signing the termination letter"
    }

    dimension_group: hris_termination_last_date_of_work {
      group_label: "Terminations"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.hris_termination_last_date_of_work ;;
      description: "Date of the last work day"
    }

    dimension_group: hris_termination_client_confirmed_at {
      group_label: "Terminations"
      type: time
      timeframes: [
        time,
      ]
      sql: ${TABLE}.hris_termination_client_confirmed_at ;;
      description: "Datetime when client confirmed contract termination. Action = 'CLIENT_CONFIRMED'"
    }

    dimension: shield_has_early_termination_mta {
      group_label: "Contract COR specific info"
      type: yesno
      sql: ${TABLE}.shield_has_early_termination_mta ;;
      description: "Shows true if the shielded (COR) contract has mutual agreement for early termination."
    }

    dimension: msa_type {
      group_label: "MSA Data"
      type: string
      sql: ${TABLE}.msa_type ;;
      description: "Type of MSA (shield_msa, eor_msa, gp_client_agreement, or peo_csa)"
    }

    dimension: msa_admin_dash_link {
      group_label: "MSA Data"
      type: string
      sql: ${TABLE}.msa_admin_dash_link ;;
      description: "URL of MSA contract on Admin."
    }

    dimension_group: msa_effective_date {
      group_label: "MSA Data"
      type: time
      timeframes: [
        time,
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.msa_effective_date ;;
      description: "Timestamp when the latest MSA is effective from."
    }

    dimension_group: msa_deel_signed_at {
      group_label: "MSA Data"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.msa_deel_signed_at ;;
      description: "Timestamp when MSA was signed by Deel."
    }

    dimension_group: msa_client_signed_at {
      group_label: "MSA Data"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.msa_client_signed_at ;;
      description: "Timestamp when the MSA was signed by client."
    }

    dimension_group: msa_created_at {
      group_label: "MSA Data"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.msa_created_at ;;
      description: "Timestamp when MSA was created"
    }

    dimension_group: msa_updated_at {
      group_label: "MSA Data"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.msa_updated_at ;;
      description: "Timestamp when MSA was last updated"
    }

    dimension: cdd1_status {
      group_label: "CDD Screenings"
      type: string
      sql: ${TABLE}.cdd1_status ;;
      description: "Status of the last cdd1 screening"
    }

    dimension: cdd1_screening_number_per_organization {
      group_label: "CDD Screenings"
      type: number
      sql: ${TABLE}.cdd1_screening_number_per_organization ;;
      description: "Number of screening made per organization"
    }

    dimension: cdd1_date_of_screening {
      group_label: "CDD Screenings"
      type: date
      sql: ${TABLE}.cdd1_date_of_screening ;;
      description: "Date of the screening if organization has at least 1 screening"
    }

    dimension_group: cdd1_created_at {
      group_label: "CDD Screenings"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.cdd1_created_at ;;
      description: "Timestamp of creation of the cdd1 screening"
    }

    dimension_group: cdd1_updated_at {
      group_label: "CDD Screenings"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.cdd1_updated_at ;;
      description: "Timestamp of update of the cdd1 screening"
    }

    dimension: cdd2_status {
      group_label: "CDD Screenings"
      type: string
      sql: ${TABLE}.cdd2_status ;;
      description: "Status of the cdd1 screening"
    }

    dimension_group: cdd2_created_at {
      group_label: "CDD Screenings"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.cdd2_created_at ;;
      description: "Timestamp of creation of the  cdd1 screening"
    }

    dimension_group: cdd2_updated_at {
      group_label: "CDD Screenings"
      type: time
      timeframes: [
        time
      ]
      sql: ${TABLE}.cdd2_updated_at ;;
      description: "Timestamp of update of the cdd1 screening"
    }

    dimension: has_work_visa {
      group_label: "Visa Dimensions"
      type: yesno
      sql: ${TABLE}.has_work_visa ;;
      description: "Boolean flag to identify if worker has work visa from contract object. Valid for eor and gp contracts."
    }

    dimension: is_visa_sponsored_by_deel {
      group_label: "Visa Dimensions"
      type: yesno
      sql: ${TABLE}.is_visa_sponsored_by_deel ;;
      description: "Whether or not the visa type is supported by deel"
    }

    dimension: is_employment_country_different_than_nationality {
      group_label: "Visa Dimensions"
      type: yesno
      sql: ${TABLE}.worker_citizen_country <> ${TABLE}.contract_country ;;
      description: "Is the worker working on a different country than its citinzenship?"
    }

    dimension: unique_months_generating_revenue {
      group_label: "Contract Revenue"
      type: number
      sql: ${TABLE}.unique_months_generating_revenue ;;
      description: "Number of unique months the contract generates revenue"
    }

    dimension: avg_monthly_revenue {
      group_label: "Contract Revenue"
      type: string
      sql: ${TABLE}.avg_monthly_revenue ;;
      description: "Average monthly revenue of the contract. Total revenue divided by number of unique months the contract generates revenue"
    }

    dimension: avg_monthly_saas_revenue_last_6_months {
      type: number
      group_label: "Revenue"
      sql: ${TABLE}.avg_monthly_saas_revenue_last_6_months ;;
      description: "Avg monthly SaaS revenue generated by the contract in the last 6 closed months"
    }

    dimension: total_revenue {
      group_label: "Contract Revenue"
      type: string
      sql: ${TABLE}.total_revenue ;;
      description: "Total revenue generated by the contract."
    }

    dimension: first_revenue_date {
      group_label: "Contract Revenue"
      type: date
      sql: ${TABLE}.first_revenue_date ;;
      description: "Date that the first revenue is recorded for the contract."
    }

    dimension: contract_id_next {
      group_label: "Contract Movements"
      type: number
      sql: ${TABLE}.contract_id_next ;;
      description: "Id of the next contract"
    }

    dimension: contract_type_group_next {
      group_label: "Contract Movements"
      type: string
      sql: ${TABLE}.contract_type_group_next ;;
      description: "Contract type group of the next contract"
    }

    dimension: contract_type_main_next {
      group_label: "Contract Movements"
      type: string
      sql: ${TABLE}.contract_type_main_next ;;
      description: "Contract type main of the next contract"
    }

    dimension: days_to_reactivate {
      group_label: "Contract Movements"
      type: number
      sql: ${TABLE}.days_to_reactivate ;;
      description: "Days between the deactivation of the previous contract and activation of the contract"
    }

    dimension: reactivation_is_within_abs90_days {
      group_label: "Contract Movements"
      type: yesno
      sql: ${TABLE}.reactivation_is_within_abs90_days ;;
      description: "Boolean showing if days between prev contract deactivation and next contract activation is within -90 and 90 days."
    }

    dimension: is_activated_before_reactivation {
      group_label: "Contract Movements"
      type: yesno
      sql: ${TABLE}.is_activated_before_reactivation ;;
      description: "Boolean showing whether the next contract is activated before the deactivation of the previous contract."
    }

    dimension_group: deactivated_at_next {
      group_label: "Contract Movements"
      type: time
      timeframes: [
        date,
        week,
        month
      ]
      sql: ${TABLE}.deactivated_at_next ;;
      description: "Timestamp when the next contract is deactivated"
    }

    dimension_group: activated_at_next {
      group_label: "Contract Movements"
      type: time
      timeframes: [
        date,
        week,
        week_of_year,
        month
      ]
      sql: ${TABLE}.activated_at_next ;;
      description: "Timestamp when the next contract is deactivated"
    }

    dimension: count_equity_tax_events_by_client {
      group_label: "Equity"
      type: number
      sql: ${TABLE}.count_equity_tax_events_by_client ;;
      description: "Number of equity tax events created by the client per given contract."
    }

    dimension: count_equity_tax_events_by_deel_admin {
      group_label: "Equity"
      type: number
      sql: ${TABLE}.count_equity_tax_events_by_deel_admin ;;
      description: "Number of equity tax events created by Deel admin per given contract."
    }

####BENEFITS####

  dimension: is_healthcare_benefit_offered {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_healthcare_benefit_offered ;;
    description: "Flag (T/F) indicating if healthcare benefit was ever offered to an employee, empty for IC and PEO contracts"
  }

  dimension: is_life_benefit_offered {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_life_benefit_offered ;;
    description: "Flag (T/F) indicating if life benefit was ever offered to an employee, empty for IC and PEO contracts"
  }

  dimension: is_pension_benefit_offered {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_pension_benefit_offered ;;
    description: "Flag (T/F) indicating if pension benefit was ever offered to an employee, empty for IC and PEO contracts"
  }

  dimension: is_meal_voucher_offered {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_meal_voucher_offered ;;
    description: "Flag (T/F) indicating if meal voucher benefit was ever offered to an employee, empty for IC and PEO contracts"
  }

  dimension: is_fertility_benefit_offered {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_fertility_benefit_offered ;;
    description: "Flag (T/F) indicating if fertility benefit was ever offered to an employee, empty for IC and PEO contracts"
  }

  dimension: is_mental_health_benefit_offered {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_mental_health_benefit_offered ;;
    description: "Flag (T/F) indicating if mental health benefit was ever offered to an employee, empty for IC and PEO contracts"
  }

  dimension: is_enrolled_to_healthcare_benefit {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_enrolled_to_healthcare_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a healthcare benefit, empty for IC and PEO contracts"
  }

  dimension: is_enrolled_to_life_benefit {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_enrolled_to_life_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a life benefit, empty for IC and PEO contracts"
  }

  dimension: is_enrolled_to_pension_benefit {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_enrolled_to_pension_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a pension benefit, empty for IC and PEO contracts"
  }

  dimension: is_enrolled_to_meal_voucher_benefit {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_enrolled_to_meal_voucher_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a meal_voucher benefit, empty for IC and PEO contracts"
  }

  dimension: is_enrolled_to_mental_health_benefit {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_enrolled_to_mental_health_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a mental_health benefit, empty for IC and PEO contracts"
  }

  dimension: is_enrolled_to_fertility_benefit {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_enrolled_to_fertility_benefit ;;
    description: "Flag (T/F) indicating if employee is currently enrolled to a fertility benefit, empty for IC and PEO contracts"
  }

  dimension: is_healthcare_benefit_mandatory {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_healthcare_benefit_mandatory ;;
    description: "Flag (T/F) indicating if healthcare benefit is mandatory for the employee, empty for IC and PEO contracts"
  }

  dimension: is_life_benefit_mandatory {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_life_benefit_mandatory ;;
    description: "Flag (T/F) indicating if life benefit is mandatory for the employee, empty for IC and PEO contracts"
  }

  dimension: is_pension_benefit_mandatory {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_pension_benefit_mandatory ;;
    description: "Flag (T/F) indicating if pension benefit is mandatory for the employee, empty for IC and PEO contracts"
  }

  dimension: is_meal_voucher_benefit_mandatory {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_meal_voucher_benefit_mandatory ;;
    description: "Flag (T/F) indicating if meal_voucher benefit is mandatory for the employee, empty for IC and PEO contracts"
  }

  dimension: is_fertility_benefit_mandatory {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_fertility_benefit_mandatory ;;
    description: "Flag (T/F) indicating if fertility benefit is mandatory for the employee, empty for IC and PEO contracts"
  }

  dimension: is_mental_health_benefit_mandatory {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_mental_health_benefit_mandatory ;;
    description: "Flag (T/F) indicating if mental_health benefit is mandatory for the employee, empty for IC and PEO contracts"
  }

  dimension: is_ben_admin {
    group_label: "Benefits"
    type: yesno
    sql: ${TABLE}.is_ben_admin ;;
    description: "Flag (T/F) indicating if benefit is managed through internal benAdmin"
  }

  dimension: is_dfs_contract {
    type:  yesno
    group_label: "Contract Core Info"
    description: "Flag indicating whether or not the contract is a DFS contract"
    sql: ${TABLE}.is_dfs_contract ;;
  }

  dimension: internal_benefit_broker_region {
    type: string
    group_label: "Benefits"
    sql:
    CASE
      -- North America
      WHEN ${TABLE}.contract_country IN (
        'CA', 'US', 'MX', 'CR', 'GT', 'DO', 'HN', 'SV', 'PR', 'PA', 'NI', 'JM',
        'BZ', 'CU', 'HT', 'BB', 'BS', 'TT'
      )
      THEN 'North America'

      -- South America
      WHEN ${TABLE}.contract_country IN (
      'BR', 'CO', 'AR', 'CL', 'PE', 'EC', 'UY', 'PY', 'BO', 'VE', 'GY', 'SR'
      )
      THEN 'South America'

      -- Europe
      WHEN ${TABLE}.contract_country IN (
      'GB', 'ES', 'DE', 'NL', 'FR', 'IT', 'PT', 'IE', 'PL', 'CH', 'SE', 'AT',
      'DK', 'BG', 'RO', 'GR', 'BE', 'FI', 'RS', 'HU', 'NO', 'HR', 'CZ', 'RU',
      'LT', 'TR', 'CY', 'EE', 'LU', 'MT', 'SK', 'MK', 'UA', 'IS', 'BY', 'AL',
      'XK', 'BA', 'SI', 'MD', 'ME', 'LV', 'AD', 'LI', 'MC', 'SM', 'VA'
      )
      THEN 'Europe'

      -- Asia
      WHEN ${TABLE}.contract_country IN (
      'IN', 'PH', 'AE', 'CN', 'JP', 'MY', 'VN', 'SG', 'TW', 'HK', 'IL', 'KR',
      'ID', 'TH', 'PK', 'GE', 'LK', 'AM', 'KZ', 'BD', 'JO', 'QA', 'NP', 'KH',
      'UZ', 'BH', 'AZ', 'OM', 'MN', 'SA', 'IQ', 'IR', 'KW', 'LB', 'AF', 'MM',
      'KG', 'KP'
      )
      THEN 'Asia'

      -- Africa
      WHEN ${TABLE}.contract_country IN (
      'ZA', 'EG', 'KE', 'MA', 'NG', 'TN', 'GH', 'MU', 'UG', 'CI', 'SN', 'ET',
      'RW', 'CM', 'ZM', 'NA', 'MG', 'DZ', 'AO', 'CD', 'LY', 'MZ', 'SD', 'TZ',
      'ZW'
      )
      THEN 'Africa'

      -- Oceania
      WHEN ${TABLE}.contract_country IN ('AU', 'NZ', 'PG', 'FJ', 'WS', 'SB', 'VU')
      THEN 'Oceania'

      -- Fallback for any other values
      ELSE 'Other'
      END ;;
  }

  dimension: internal_benefit_broker_name {
    type: string
    group_label: "Benefits"
    sql:
    CASE
      -- Carlos
      WHEN ${internal_benefit_broker_region} IN ('Africa','Europe')

      THEN  'Carlos/Lauren'

      --Christine
      WHEN ${internal_benefit_broker_region} IN ('South America','North America')

      THEN  'Christine/Victoria'
      --Carol
      WHEN ${internal_benefit_broker_region} IN ('Asia','Oceania')

      THEN  'Carol/Maria'

      -- Fallback for any other values
      ELSE 'Other'
      END ;;
  }

  }

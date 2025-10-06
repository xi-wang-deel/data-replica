view: peo_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.peo.dim_peo_contracts
    -- if prod -- analytics.peo.dim_peo_contracts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/25/23;;
## Updated date:10/25/23;;
## Description: Table contains all PEO contract related data. This table is base for PEO contracts data and PEO onboardings.;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: deel_contract_id {
    type: number
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Deel contract id to have the relation between the backend Deel contract"
  }

  dimension: peo_contract_id {
    type: number
    hidden: yes
    group_label: "IDs"
    sql: ${TABLE}.peo_contract_id ;;
    description: "PEO Contract ID to have the relation between the backend Deel Addresses"
  }

  dimension: deel_address_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.deel_address_id ;;
    description: "Deel address id to have the relation between the backend Deel Addresses"
  }

  dimension: deel_contract_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Deel contract oid to map employeeNumber on PrismHR"
  }

  dimension: prism_client_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.prism_client_id ;;
    description: "PrismHR client id"
  }

  dimension: prism_employee_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.prism_employee_id ;;
    description: "PrismHR generated employee id"
  }

  dimension: peo_employee_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.worker_profile_id ;;
    description: "Table row identification value"
  }

  dimension: organization_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: client_fed_id_number {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.client_fed_id_number ;;
    description: "The client fedId number"
  }

  dimension: i9_alien_registration_number {
    type: string
    group_label: "I9 details"
    sql: ${TABLE}.i9_alien_registration_number ;;
    description: "Alien registration number or Uscis number if the employee is not an US citizen"
  }

  dimension: i94_admission_number {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.i94_admission_number ;;
    description: "I94 admission number for employees with work authorization"
  }

  dimension: i9_foreign_passport_number {
    type: string
    group_label: "I9 details"
    sql: ${TABLE}.i9_foreign_passport_number ;;
    description: "I94 admission number for employees with work authorization"
  }

  dimension: i9_passport_issuing_country {
    type: string
    group_label: "I9 details"
    sql: ${TABLE}.i9_passport_issuing_country ;;
    description: "I9 passport country of issuance for employees with work authorization"
  }

  dimension: citizen_status {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.citizen_status ;;
    description: "The employee citizenStatus on PrismHR"
  }

   dimension: citizen_status_text {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.citizen_status_text ;;
    description: "Human-readable text indicating citizen_status"
  }

  dimension: fed_file_status {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.fed_file_status ;;
    description: "The employee fedFileStatus on PrismHR"
  }

  dimension: employee_status_code {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_status_code ;;
    description: "The employeeStatusCode on PrismHR"
  }

  dimension: employee_type_code {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_type_code ;;
    description: "The employeeTypeCode on PrismHR"
  }

  dimension: benefits_group {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.benefits_group ;;
    description: "The employee benefitsGroup on PrismHR"
  }

  dimension: compensation_rate {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.compensation_rate ;;
    description: "The compensation rate (gross value) in contract payment currency"
  }

  dimension: compensation_scale {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.compensation_scale_y_or_h ;;
    description: "Contract compensation scale"
  }

  dimension: pay_method {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.pay_method ;;
    description: "The employee payMethod on PrismHR"
  }

  dimension: work_state_file_status {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.work_state_file_status ;;
    description: "Filing status for the work state"
  }

  dimension: home_state_file_status {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.home_state_file_status ;;
    description: "Filing status for the work state"
  }

  dimension: prism_contract_status {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.prism_contract_status ;;
    description: "The status of the contract related integration on Prism.
    -STARTED = Initial state for onboarding contracts, before integrating with Prism
    -IN_PROGRESS =  Currently not being used
    -ACTIVE = Contract was already created on Prism by the peo service integration"
  }

  dimension: prism_contract_admin_status {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.prism_contract_admin_status ;;
    description: "The status of the contract-related integration on Prism as displayed in Deel Admin.
    -PENDING = Initial state for onboarding contracts, before integrating with Prism
    -SYNCED = Contract was already created on Prism by the peo service integration"
  }

  dimension: job_code {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.job_code ;;
    description: "The employee jobCode on PrismHR"
  }

  dimension: gender {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.gender ;;
    description: "The employee gender on PrismHR"
  }

  dimension: marital_status {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.marital_status ;;
    description: "The employee maritalStatus on PrismHR"
  }

  dimension: work_location_code {
    type: string
    group_label: "Work Location"
    sql: ${TABLE}.work_location_code ;;
    description: "The employee workLocationCode on PrismHR"
  }

  dimension: state_code {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.contract_state ;;
    description: "The employee state code on PrismHR"
  }

  dimension: zip_code {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.zip_code ;;
    description: "The employee zip code on PrismHR"
  }

  dimension: address {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.address ;;
    description: "The employee addressLine1 on PrismHR"
  }

  dimension: city {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.city ;;
    description: "The employee city on PrismHR"
  }

  dimension: ssn {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.ssn ;;
    description: "The employee ssn on PrismHR"
  }

  dimension: first_name {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.worker_first_name ;;
    description: "The employee firstName on PrismHR"
  }

  dimension: middle_name {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.worker_middle_name ;;
    description: "The employee's middle name from his/her Deel profile"
  }

  dimension: last_name {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.worker_last_name ;;
    description: "The employee lastName on PrismHR"
  }

  dimension: pay_group {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.pay_group ;;
    description: "The employee payGroup on PrismHR"
  }

  dimension: country {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.country ;;
    description: "Country of an employee"
  }

  dimension: state {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.contract_state ;;
    description: "State/province of an employee"
  }

  dimension: admin_dash_link {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.admin_dash_link ;;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
    description: "Link to Deel Admin"
  }

  dimension: admin_contract_status {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.status ;;
    description: "Status of a contract on Deel Admin"
  }

  dimension: job_title {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.job_title_name ;;
    description: "Job title of an employee"
  }

  dimension: peo_job_title {
    type: string
    group_label: "Contract details"
    description: "Alternative PEO-scoped Job Title"
    sql: ${TABLE}.peo_job_title ;;
  }

  dimension: scope {
    type: string
    group_label: "Contract details"
    description: "PEO Job Scope"
    sql: ${TABLE}.scope ;;
  }

  dimension: employee_email {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.worker_email ;;
    description: "Email of an employee from profile table."
  }

  dimension: employee_emergency_contact_phone {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_emergency_contact_phone ;;
    description: "PEO employee emergency contact phone"
  }

  dimension: employee_emergency_contact_name {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_emergency_contact_name ;;
    description: "PEO employee emergency contact name"
  }

  dimension: employee_emergency_contact_relationship {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_emergency_contact_relationship ;;
    description: "PEO employee emergency contact relationship"
  }

  dimension: employee_emergency_contact_email {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_emergency_contact_email ;;
    description: "PEO employee emergency contact email"
  }

  dimension: employee_ethnicity {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_ethnicity ;;
    description: "PEO employee optional identification value for ethnicity"
  }

  dimension: employee_disability {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_disability ;;
    description: "PEO employee optional identification value for disability"
  }

  dimension: employee_veteran_status {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_veteran_status ;;
    description: "PEO employee union status"
  }

  dimension: employee_union_status {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.employee_union_status ;;
    description: ""
  }

  dimension: i9_section1_status {
    type: string
    group_label: "I9 details"
    sql: ${TABLE}.i9_section1_status ;;
    description: "I9 section 1 status"
  }

  dimension: i9_section2_status {
    type: string
    group_label: "I9 details"
    sql: ${TABLE}.i9_section2_status ;;
    description: "I9 section 2 status"
  }

  dimension: i9_representative_name {
    type: string
    group_label: "I9 details"
    sql: ${TABLE}.i9_representative_name ;;
    description: "I9 section 2 representative name"
  }

  dimension: i9_representative_business_name {
    type: string
    group_label: "I9 details"
    sql: ${TABLE}.i9_representative_business_name ;;
    description: "I9 section 2 representative business name"
  }

  dimension: additional_details_status {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.additional_details_status ;;
    description: "Status of an onboarding step - additional details submission"
  }

  dimension: bank_details_status {
    type: string
    group_label: "Employee details"
    sql: ${TABLE}.bank_details_status ;;
    description: "Status of an onboarding step - bank details submission"
  }

  dimension: mandatory_compliance_documents_submitted_vs_required {
    type: string
    group_label: "Compliance documents details"
    sql: ${TABLE}.mandatory_compliance_documents_submitted_vs_required ;;
    description: "Number of mandatory compliance docs provided vs mandatory docs required]"
  }

  dimension: mandatory_compliance_documents_submitted_vs_required_within_30_days {
    type: string
    group_label: "Compliance documents details"
    sql: ${TABLE}.mandatory_compliance_documents_submitted_vs_required_within_30_days ;;
    description: "Number of mandatory compliance docs provided vs mandatory docs required within 30 days after start date"
  }

  dimension: mandatory_compliance_documents_submitted_vs_required_before_start {
    type: string
    group_label: "Compliance documents details"
    sql: ${TABLE}.mandatory_compliance_documents_submitted_vs_required_before_start ;;
    description: "Number of mandatory compliance docs provided vs mandatory docs required before start"
  }

  dimension: required_compliance_documents_titles {
    type: string
    group_label: "Compliance documents details"
    sql: ${TABLE}.required_compliance_documents_titles ;;
    description: "List of titles of all required mandatory compliance documents"
  }

  dimension: submitted_compliance_documents_titles {
    type: string
    group_label: "Compliance documents details"
    sql: ${TABLE}.submitted_compliance_documents_titles ;;
    description: "List of titles of all submitted mandatory compliance documents"
  }

  dimension: missing_compliance_documents_titles {
    type: string
    group_label: "Compliance documents details"
    sql: ${TABLE}.missing_compliance_documents_titles ;;
    description: "List of titles of all missing mandatory compliance documents"
  }

  dimension: missing_compliance_documents_titles_required_before_start {
    type: string
    group_label: "Compliance documents details"
    sql: ${TABLE}.missing_compliance_documents_titles_required_before_start ;;
    description: "List of titles of missing mandatory compliance documents, required before start date"
  }


  dimension: legal_company_name_clean {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.legal_company_name_clean ;;
    description: "Clean and standardised company name from organizations table"
  }

  dimension: peo_client_id {
    type: number
    group_label: "Organization details"
    sql: ${TABLE}.peo_client_id ;;
    description: "ID of the PEO client"
  }

  dimension: client_name {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.peo_company_name ;;
    description: "Name of the client"
  }

  dimension: is_employee_profile_created {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_employee_profile_created ;;
    description: "Employee profile exists in profiles public table"
  }

  dimension: is_prism_employee_profile_created {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_prism_employee_profile_created ;;
    description: "Prism employee profile ID is populated"
  }

  dimension: is_prism_client_profile_created {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_prism_client_profile_created ;;
    description: "Prism client profile ID is populated"
  }

  dimension: has_accepted_electronic_consent_fill {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_accepted_electronic_consent_fill ;;
    description: "Flag to indicate if the employee accepted the electronic consent fill"
  }

  dimension: is_waiting_for_ssn {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_waiting_for_ssn ;;
    description: "Flag to indicate if the employee is waiting for an ssn number"
  }

  dimension: is_employee_invited_to_deel {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_employee_invited_to_deel ;;
    description: "Was invitation email sent to employee (template: PEO_EMPLOYEE_SIGNUP_INVITATION)"
  }

  dimension: has_additional_details_submitted {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_additional_details_submitted ;;
    description: "Flag (T/F) if onboarding step (additional details submitted) is completed. Data comes from employee_onboarding_steps table."
  }

  dimension: has_bank_details_submitted {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_bank_details_submitted ;;
    description: "Flag (T/F) if onboarding step (bank details submitted) is completed. Data comes from employee_onboarding_steps table."
  }

  dimension: has_all_mandatory_compliance_documents_submitted {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_all_mandatory_compliance_documents_submitted ;;
    description: "Flag (T/F) if all mandatory compliance documents were provided. Data comes from tables contract_requirements and peo_file_submissions."
  }

  dimension: has_all_mandatory_compliance_documents_required_within_30_days {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_all_mandatory_compliance_documents_required_within_30_days ;;
    description: "Flag (T/F) if all mandatory compliance documents required within 30 days were provided. Data comes from tables contract_requirements and peo_file_submissions."
  }

  dimension: has_all_mandatory_compliance_documents_required_before_start {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_all_mandatory_compliance_documents_required_before_start ;;
    description: "Flag (T/F) if all mandatory compliance documents required before start were provided. Data comes from tables contract_requirements and peo_file_submissions."
  }

  dimension: has_w4_submitted {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_w4_submitted ;;
    description: "Flag (T/F) if W-4 compliance document was provided. Data comes from tables contract_requirements and peo_file_submissions."
  }

  dimension: has_i9_section1_submitted {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_i9_section1_submitted ;;
    description: "Flag (T/F) if i9 section 1 is submitted."
  }

  dimension: has_i9_section2_representative_elected {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_i9_section2_representative_elected ;;
    description: "Flag (T/F) if a representative was elected for i9 section 2"
  }

  dimension: has_i9_section2_submitted_by_representative {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_i9_section2_submitted_by_representative ;;
    description: "Flag (T/F) if i9 section 2 is submitted and reviewed by representative"
  }

  dimension: has_wse_notice_of_peo_relationship {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_wse_notice_of_peo_relationship ;;
    description: "Flag (T/F) if WSE notice was submitted."
  }

  dimension: has_arbitration_agreement_completed {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_arbitration_agreement_completed ;;
    description: "Flag (T/F) if one of PEO documents - arbitration agreement is completed. Data comes from table peo_agreements"
  }

  dimension: has_employee_communication_consent_completed {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_employee_communication_consent_completed ;;
    description: "Flag (T/F) if one of PEO documents - communication consent is completed. Data comes from table peo_agreements"
  }

  dimension: is_client_new_instance {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_client_new_instance ;;
    description: "Flag to know if the client is a new prism instance"
  }

  dimension: is_payment_in_checks {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_payment_in_checks ;;
    description: "Flag to allow the employee to receive the payment in check and to not sync the bank info"
  }

  dimension: birth_date {
    type: date
    group_label: "Employee details"
    sql: ${TABLE}.birth_date ;;
    description: "The employee birthDate on PrismHR"
  }

  dimension_group: peo_start {
    type: time
    group_label: "Contract details"
    timeframes: [date, week, month]
    sql: ${TABLE}.peo_start_date ;;
    description: "The employee peoStartDate on PrismHR. This is when the employee started on Deel PEO, which may differ from their actual start date with the client."
  }

  dimension: orig_hire_date {
    type: date
    group_label: "Contract details"
    sql: ${TABLE}.orig_hire_date ;;
    description: "The employee origHireDate on PrismHR"
  }

  dimension: last_hire_date {
    type: date
    group_label: "Employee details"
    sql: ${TABLE}.last_hire_date ;;
    description: "The employee lastHireDate on PrismHR"
  }

  dimension: i9_alien_registration_expiration_date {
    type: date
    group_label: "I9 details"
    sql: ${TABLE}.i9_alien_registration_expiration_date ;;
    description: "Alien registration expiration in format (YYYY-MM-DD format) for employees with work authorization"
  }

  dimension_group: created {
    type: time
    group_label: "Contract details"
    timeframes: [time, date, week, day_of_week ,month]
    sql: ${TABLE}.created_at ;;
    description: "Date of the record creation"
  }

  dimension_group: updated {
    type: time
    group_label: "Contract details"
    timeframes: [
      time
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date of the record last update"
  }

  dimension_group: employee_profile_created {
    type: time
    group_label: "Employee details"
    timeframes: [
      time
    ]
    sql: ${TABLE}.employee_profile_created_at ;;
    description: "Timestamp when employee profile was created"
  }

  dimension_group: employee_accepted_electronic_consent_fill {
    type: time
    group_label: "Employee details"
    timeframes: [
      time
    ]
    sql: ${TABLE}.employee_accepted_electronic_consent_fill_at ;;
    description: "Timestamp in which the acceptedElectronicConsentFill was accepted or rejected"
  }

  dimension_group: employee_acknowledged_wse_notice {
    type: time
    group_label: "Employee details"
    timeframes: [
      time
    ]
    sql: ${TABLE}.employee_acknowledged_wse_notice_at ;;
    description: "Timestamp in which the WSE notice was acknowledged"
  }

  dimension_group: i9section2_updated {
    type: time
    group_label: "I9 details"
    timeframes: [
      time,
    ]
    sql: ${TABLE}.i9section2_updated_at ;;
    description: "Timestamp when I9 section 1 record was last updated"
  }

  dimension_group: timestamp_all_mandatory_compliance_documents_submitted {
    type: time
    group_label: "Compliance documents details"
    timeframes: [
      time,
      date,
    ]
    sql: ${TABLE}.timestamp_all_mandatory_compliance_documents_submitted ;;
    description: "Timestamp when all mandatory compliance documents were submitted."
  }

  dimension_group: i9_section_1_approved_at {
    type: time
    group_label: "I9 details"
    timeframes: [
      time,
      date,
    ]
    sql: ${TABLE}.i9_section_1_approved_at ;;
    description: "TI9 section 1 approval timestamp (PEO clients have the option to reject or approve an I9 if they choose to or if data is wrong)"
  }

  dimension_group: i9_section_1_rejected_at {
    type: time
    group_label: "I9 details"
    timeframes: [
      time,
      date,
    ]
    sql: ${TABLE}.i9_section_1_rejected_at ;;
    description: "I9 section 1 rejection timestamp (PEO clients have the option to reject or approve an I9 if they choose to or if data is wrong)"
  }

  dimension_group: activated_at {
    type: time
    group_label: "Activity details"
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.activated_at ;;
  }

  dimension_group: deactivated_at {
    type: time
    group_label: "Activity details"
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.deactivated_at ;;
  }

  dimension: is_active {
    type: yesno
    group_label: "Activity details"
    sql: ${TABLE}.is_active_now ;;
  }

  dimension_group: client_activated_at {
    type: time
    group_label: "Activity details"
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.client_activated_at ;;
  }

  dimension_group: client_deactivated_at {
    type: time
    group_label: "Activity details"
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.client_deactivated_at ;;
  }

  dimension: is_client_active {
    type: yesno
    group_label: "Activity details"
    sql: ${TABLE}.is_client_active ;;
  }

  dimension_group: org_first_peo_contract_created_at {
    type: time
    group_label: "Activity details"
    description: "Timestamp when the organization's first PEO contracted was created"
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.org_first_peo_contract_created_at ;;
  }

  dimension: is_org_first_peo_contract_created {
    type: yesno
    group_label: "Activity details"
    description: "Flag indicating whether the contract was the first PEO contract (or part of the first batch of PEO contracts) created by the organization"
    sql: ${TABLE}.is_org_first_peo_contract_created ;;
  }

  dimension: peo_prospect_id {
    type: number
    sql: ${TABLE}.peo_prospect_id ;;
    description: "Table row identification value"
  }

  dimension: prospects_public_id {
    type: string
    sql: ${TABLE}.prospects_public_id ;;
    group_label: "Prospects"
    description: "Public ID of the prospect"
  }

  dimension: prospects_organization_name {
    type: string
    sql: ${TABLE}.prospects_organization_name ;;
    group_label: "Prospects"
    description: "Record public unique id"
  }

  dimension: prospects_contact_name {
    type: string
    sql: ${TABLE}.prospects_contact_name ;;
    group_label: "Prospects"
    description: "Contact name of the prospect"
  }

  dimension: prospects_owned_by_peo_specialist {
    type: yesno
    sql: ${TABLE}.prospects_owned_by_peo_specialist ;;
    group_label: "Prospects"
    description: "Flag to indicate if the PEO specialist have ownership of the prospect onboarding"
  }

  dimension: prospects_deel_profile_id {
    type: number
    sql: ${TABLE}.prospects_deel_profile_id ;;
    group_label: "Prospects"
    description: "Profile ID of the prospect"
  }

  dimension: prospects_organization_id {
    type: number
    sql: ${TABLE}.prospects_organization_id ;;
    group_label: "Prospects"
    description: "Organization ID of the prospect"
  }

  dimension: prospects_services {
    type: string
    sql: ${TABLE}.prospects_services ;;
    group_label: "Prospects"
    description: "Services included in the prospect"
  }

  dimension: prospects_has_epli_insurance {
    type: yesno
    sql: ${TABLE}.prospects_has_epli_insurance ;;
    group_label: "Prospects"
    description: "Flag to indicate of prospect has EPLI insurance"
  }

  dimension_group: prospects_created_at {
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
    sql: ${TABLE}.prospects_created_at ;;
    group_label: "Prospects Created at"
    label: ""
    description: "Creation timestamp of the prospect"
  }

  dimension_group: prospects_updated_at {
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
    sql: ${TABLE}.prospects_updated_at ;;
    group_label: "Prospects Updated at"
    label: ""
    description: "Last Update timestamps of the prospect"
  }

  dimension: prospects_current_status {
    type: string
    sql: ${TABLE}.prospects_current_status ;;
    group_label: "Prospects"
    description: "Current status of the prospect"
  }

  dimension_group: prospects_entity_created_at {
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
    sql: ${TABLE}.prospects_entity_created_at ;;
    group_label: "Prospects Entity created at"
    label: ""
    description: "Entity created timestamp"
  }

  dimension_group: prospects_profile_created_at {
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
    sql: ${TABLE}.prospects_profile_created_at ;;
    group_label: "Prospects Profile created at"
    label: ""
    description: "Profile created timestamp"
  }
  dimension: termination_reason {
    type: string
    group_label: "Termination details"
    description: "Reason of the employee termination"
    sql: ${TABLE}.termination_reason ;;
  }

  dimension: termination_type {
    type: string
    group_label: "Termination details"
    description: "Type of the termination"
    sql: ${TABLE}.termination_type ;;
  }

  dimension: termination_status {
    type: string
    group_label: "Termination details"
    description: "Status of the termination"
    sql: ${TABLE}.termination_status ;;
  }

  dimension: termination_eligible_for_rehire {
    type: string
    group_label: "Termination details"
    description: "The flag to indicate if the employee is eligible for rehire"
    sql: ${TABLE}.termination_eligible_for_rehire ;;
  }

  dimension: termination_eligible_for_rehire_reason {
    type: string
    group_label: "Termination details"
    description: "The reason why the option eligible for rehire was selected"
    sql: ${TABLE}.termination_eligible_for_rehire_reason ;;
  }

  dimension: termination_has_informed_employee {
    type: yesno
    group_label: "Termination details"
    description: "Flag indicating if employee has been informed of termination"
    sql: ${TABLE}.termination_has_informed_employee ;;
  }

  dimension: termination_is_sensitive {
    type: yesno
    group_label: "Termination details"
    description: "Flag indiciating if termination contains sensitive details"
    sql: ${TABLE}.termination_is_sensitive ;;
  }

  dimension: termination_desired_contract_end_date {
    type: date
    group_label: "Termination details"
    description: "Date of the desire end contract"
    sql: ${TABLE}.termination_desired_contract_end_date ;;
  }

  dimension: days_missed_past_72_sla {
    type: number
    sql: ${TABLE}.days_missed_past_72_sla ;;
    description: "Number of days (excluding weekends) past the 72-hour SLA from the contract's creation date"
  }

  dimension_group: address_updated {
    type: time
    group_label: "Employee details"
    description: "Timestamp when address was updated to its current value"
    timeframes: [
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.address_updated_at ;;
  }

  dimension_group: termination_created {
    label: ""
    type: time
    timeframes: [
      time,
      date,
      month,
      week,
      week_of_year,
      day_of_week
    ]
    group_label: "Termination Created at"
    description: "Timestamp when PEO Termination was created"
    sql: ${TABLE}.termination_created_at ;;
  }

  dimension_group: termination_updated {
    label: ""
    type: time
    timeframes: [
      time,
      date,
      month,
      week,
      week_of_year,
      day_of_week
    ]
    group_label: "Termination Updated at"
    description: "Timestamp when PEO Termination was updated"
    sql: ${TABLE}.termination_updated_at ;;
  }

  dimension_group: client_legal_entity_created {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Creation timestamp of the PEO client's legal entity"
    sql: ${TABLE}.client_legal_entity_created_at ;;
  }

  dimension_group: client_salesforce_opportunity_close {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Date when the salesforce opportunity corresponding to the PEO client was closed"
    sql: ${TABLE}.client_salesforce_opportunity_close_date ;;
  }

  dimension_group: prism_active_date {
    label: ""
    type: time
    timeframes: [
      date,
      month,
      week,
      week_of_year,
      day_of_week
    ]
    group_label: "Prism active at"
    description: "Date when the employee was synced with prism"
    sql: ${TABLE}.prism_active_date ;;
  }

  dimension_group: status_onboarding {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is onboarding"
    sql: ${TABLE}.status_onboarding_at ;;
  }

  dimension_group: status_in_progress {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is in progress"
    sql: ${TABLE}.status_in_progress_at ;;
  }

  dimension_group: status_waiting_for_employee_sign {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is waiting for employee sign"
    sql: ${TABLE}.status_waiting_for_employee_sign_at ;;
  }

  dimension_group: status_onboarded {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is onboarded"
    sql: ${TABLE}.status_onboarded_at ;;
  }

  dimension_group: status_under_review {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is under review"
    sql: ${TABLE}.status_under_review_at ;;
  }

  dimension_group: status_user_cancelled {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is cancelled"
    sql: ${TABLE}.status_user_cancelled_at ;;
  }

  dimension_group: status_waiting_for_contractor_sign {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is waiting for contractor sign"
    sql: ${TABLE}.status_waiting_for_contractor_sign_at ;;
  }

  dimension_group: status_completed {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Admin status is completed"
    sql: ${TABLE}.status_completed_at ;;
  }

  dimension_group: step_sign_up_completed {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when contract completed sign-up onboarding step"
    sql: ${TABLE}.sign_up_date ;;
  }

  dimension_group: step_additional_details_completed {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when step additional details is completed"
    sql: ${TABLE}.additional_docs_submitted_date ;;
  }

  dimension_group: step_bank_details_completed {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when step bank details is completed"
    sql: ${TABLE}.bank_details_completed_date ;;
  }

  dimension_group: step_compliance_documents_completed {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when step compliance documents is completed"
    sql: ${TABLE}.compliance_docs_submitted_date ;;
  }

  dimension_group: services_selected {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    description: "Timestamp when services are selected for the PEO contract"
    sql: ${TABLE}.services_selected_timestamp ;;
  }

  dimension_group: prism_contract_status_started_at {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when the PEO contract status was turned to 'STARTED' on Prism"
    sql: ${TABLE}.prism_contract_status_started_at ;;
  }

  dimension_group: ghq_started {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when GHQ is started for the PEO contract"
    sql: ${TABLE}.ghq_started_timestamp ;;
  }

  dimension_group: ghq_submitted {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when GHQ is submitted for the PEO contract"
    sql: ${TABLE}.ghq_submitted_timestamp ;;
  }

  dimension_group: ru_started {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Risk Underwriting is started for the PEO contract"
    sql: ${TABLE}.ru_started_timestamp ;;
  }

  dimension_group: ru_submitted {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when Risk Underwriting is submitted for the PEO contract"
    sql: ${TABLE}.ru_submitted_timestamp ;;
  }

  dimension_group: peo_csa_signed {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when CSA is signed"
    sql: ${TABLE}.msa_client_signed_at ;;
  }

  dimension_group: invitation_email_sent {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when invitation email is sent for the PEO contract"
    sql: ${TABLE}.invitation_date ;;
  }

  dimension_group: first_payroll_issued_at {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "Status"
    description: "Timestamp when first payroll was issued for the PEO contract"
    sql: ${TABLE}.peo_first_payment_at ;;
  }

  dimension: is_qle_compliance_doc_submitted {
    type: yesno
    group_label: "Flags"
    description: "Boolean indicating if QLE Compliance Doc has been submitted for the contract"
    sql: ${TABLE}.is_qle_compliance_doc_submitted ;;
  }

  dimension: qle_compliance_doc_status {
    type: yesno
    group_label: "Status"
    description: "Status of QLE Compliance Doc Submission"
    sql: ${TABLE}.qle_compliance_doc_status ;;
  }

  dimension_group: qle_compliance_doc_submitted_at {
    type: time
    timeframes: [
      date,
      month,
      week
    ]
    group_label: "QLE Compliance doc submitted at"
    label: ""
    description: "Time of QLE Compliance Doc Submission"
    sql: ${TABLE}.qle_compliance_doc_submitted_at ;;
  }

  dimension: severance_type {
    type: string
    group_label: "Termination details"
    description: "Type of calculation for severance amount"
    sql: ${TABLE}.termination_severance_type ;;
  }

  dimension: i9_document_1_document_name {
    type: string
    sql: ${TABLE}.i9_document_1_document_name ;;
    description: "Document name of 1st document submitted for I9 Section 2"
  }

  dimension: i9_document_1_document_number {
    type: string
    sql: ${TABLE}.i9_document_1_document_number ;;
    description: "Document number of 1st document submitted for I9 Section 2"
  }

  dimension: i9_document_1_issuing_authority {
    type: string
    sql: ${TABLE}.i9_document_1_issuing_authority ;;
    description: "Issuing authority of 1st document submitted for I9 Section 2"
  }

  dimension_group: i9_document_1_expiration_date {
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
    sql: ${TABLE}.i9_document_1_expiration_date ;;
    description: "Expiration date of 1st document submitted for I9 Section 2"
  }

  dimension: i9_document_1_document_type_code {
    type: string
    sql: ${TABLE}.i9_document_1_document_type_code ;;
    description: "Document code of 1st document submitted for I9 Section 2"
  }

  dimension: i9_document_1_document_category {
    type: string
    sql: ${TABLE}.i9_document_1_document_category ;;
    description: "Document category (e.g. List A, List B, List C) of 1st document submitted for I9 Section 2"
  }

  dimension: i9_document_2_document_name {
    type: string
    sql: ${TABLE}.i9_document_2_document_name ;;
    description: "Document name of 2nd document submitted for I9 Section 2"
  }

  dimension: i9_document_2_document_number {
    type: string
    sql: ${TABLE}.i9_document_2_document_number ;;
    description: "Document number of 2nd document submitted for I9 Section 2"
  }

  dimension: i9_document_2_issuing_authority {
    type: string
    sql: ${TABLE}.i9_document_2_issuing_authority ;;
    description: "Issuing authority of 2nd document submitted for I9 Section 2"
  }

  dimension_group: i9_document_2_expiration_date {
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
    sql: ${TABLE}.i9_document_2_expiration_date ;;
    description: "Expiration date of 2nd document submitted for I9 Section 2"
  }

  dimension: i9_document_2_document_type_code {
    type: string
    sql: ${TABLE}.i9_document_2_document_type_code ;;
    description: "Document code of 2nd document submitted for I9 Section 2"
  }

  dimension: i9_document_2_document_category {
    type: string
    sql: ${TABLE}.i9_document_2_document_category ;;
    description: "Document category (e.g. List A, List B, List C) of 2nd document submitted for I9 Section 2"
  }

  dimension: i9_document_3_document_name {
    type: string
    sql: ${TABLE}.i9_document_3_document_name ;;
    description: "Document name of 3rd document submitted for I9 Section 2"
  }

  dimension: i9_document_3_document_number {
    type: string
    sql: ${TABLE}.i9_document_3_document_number ;;
    description: "Document number of 3rd document submitted for I9 Section 2"
  }

  dimension: i9_document_3_issuing_authority {
    type: string
    sql: ${TABLE}.i9_document_3_issuing_authority ;;
    description: "Issuing authority of 3rd document submitted for I9 Section 2"
  }

  dimension_group: i9_document_3_expiration_date {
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
    sql: ${TABLE}.i9_document_3_expiration_date ;;
    description: "Expiration date of 3rd document submitted for I9 Section 2"
  }

  dimension: i9_document_3_document_type_code {
    type: string
    sql: ${TABLE}.i9_document_3_document_type_code ;;
    description: "Document code of 3rd document submitted for I9 Section 2"
  }

  dimension: i9_document_3_document_category {
    type: string
    sql: ${TABLE}.i9_document_3_document_category ;;
    description: "Document category (e.g. List A, List B, List C) of 3rd document submitted for I9 Section 2"
  }

  dimension: termination_termination_reason {
    type: string
    sql: ${TABLE}.termination_termination_reason ;;
    description: "Voluntary / Involuntary reason"
  }

  dimension: work_location_name {
    type: string
    group_label: "Work Location"
    description: "Name of the work location."
    sql: ${TABLE}.work_location_name ;;
  }

  dimension_group: work_location_created_at {
    type: time
    timeframes: [time, date, week, month, quarter, year]
    group_label: "Work Location"
    description: "Timestamp when the work location was created."
    sql: ${TABLE}.work_location_created_at ;;
  }

  dimension: peo_hrx_manager_user_id {
    type: number
    group_label: "Contract details"
    sql: ${TABLE}.peo_hrx_manager_user_id ;;
    description: "User ID of PEO HRX Manager. Scoped by Legal Entity"
  }

  dimension: peo_hrx_manager_email {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.peo_hrx_manager_email ;;
    description: "Email Address of PEO HRX Manager. Scoped by Legal Entity"
  }

  dimension: peo_hrx_manager_full_name {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.peo_hrx_manager_full_name ;;
    description: "Full Name of PEO HRX Manager. Scoped by Legal Entity"
  }

  dimension: is_rehire {
    type: yesno
    group_label: "Contract details"
    sql: ${TABLE}.is_rehire ;;
    description: "Flag (T/F) indicating if contract was created through the rehire flow"
  }


}

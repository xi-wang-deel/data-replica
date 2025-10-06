access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: contract_personal_information {
  required_access_grants: [can_access_pii_data]
  sql_table_name:
    -- if dev -- dev_analytics.core.contract_personal_information
    -- if prod -- analytics.core.contract_personal_information
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner:'EOR & IC Data Analytics Team' ;;
  ## Cretion Date: 2023-11-10
  ## Objective: This view shows personal information at contract level. This data is mostly used by benefits team for
  ## operational purposes (send reports to benefits providers) and will replace old sources used by benefit reporting
  ## as of now the scope of this table is EOR and GP contracts
  ## dev owner is Diego Segovia

  ##################
  #---DIMENSIONS---#
  ##################

  dimension: contract_id {
    group_label: "IDs"
    description: "Unique identifier of table"
    primary_key: yes
    type: string
    sql: ${TABLE}.contract_id  ;;
  }

  dimension: employee_id {
    group_label: "IDs"
    description: "Unique employee identifier"
    type: string
    sql: ${TABLE}.employee_id  ;;
  }

  dimension: employee_oid {
    group_label: "IDs"
    description: "Unique employee identifier"
    type: string
    sql: ${TABLE}.employee_oid  ;;
  }

  dimension: contract_type {
    group_label: "Contract info"
    description: "This is a mix of contract types and subtypes"
    type: string
    sql: ${TABLE}.contract_type  ;;
  }

  dimension: first_name {
    group_label: "Worker info"
    description: "First name of worker"
    type: string
    sql: ${TABLE}.first_name  ;;
  }

  dimension: last_name {
    group_label: "Worker info"
    description: "Last name of worker"
    type: string
    sql: ${TABLE}.last_name  ;;
  }

  dimension: bank_information_full_name {
    group_label: "Bank Data"
    description: "Full name of worker from bank details"
    type: string
    sql: ${TABLE}.bank_information_full_name  ;;
  }

  dimension: name_chinese {
    group_label: "Worker info"
    description: "Full name of worker in chinese from additional details"
    type: string
    sql: ${TABLE}.name_chinese ;;
  }

  dimension: gender {
    group_label: "Worker info"
    description: "Gender of worker"
    type: string
    sql: ${TABLE}.gender  ;;
  }

  dimension: social_security_number {
    group_label: "Worker info"
    description: "Worker's social security number"
    type: string
    sql: ${TABLE}.ssn  ;;
  }

  dimension: passport_number {
    group_label: "Worker info"
    description: "Worker's passport number"
    type: string
    sql: ${TABLE}.passport_number  ;;
  }

  dimension: passport_validity_date {
    group_label: "Worker info"
    description: "Worker's passport validity date"
    type: date
    sql: ${TABLE}.passport_validity_date  ;;
  }

  dimension: id_number {
    group_label: "Worker info"
    description: "Worker's ID number"
    type: string
    sql: ${TABLE}.id_number  ;;
  }

  dimension: finnish_personal_id_number {
    group_label: "Worker info"
    description: "Worker's Finnish ID number"
    type: string
    sql: ${TABLE}.finnish_personal_id_number  ;;
  }

  dimension: ae_emirates_id_number {
    group_label: "Worker info"
    description: "Worker's AE Emirates ID number"
    type: string
    sql: ${TABLE}.ae_emirates_id_number  ;;
  }

  dimension: id_validity_date {
    group_label: "Worker info"
    description: "Worker's ID validity date"
    type: date
    sql: ${TABLE}.id_validity_date  ;;
  }

  dimension: email {
    group_label: "Worker info"
    description: "Worker's email"
    type: string
    sql: ${TABLE}.email  ;;
  }

  dimension: street {
    group_label: "Worker info"
    description: "Worker's street as per contract"
    type: string
    sql: ${TABLE}.street  ;;
  }

  dimension: city {
    group_label: "Worker info"
    description: "Worker's city as per contract"
    type: string
    sql: ${TABLE}.city  ;;
  }

  dimension: state {
    group_label: "Worker info"
    description: "Worker's state as per contract"
    type: string
    sql: ${TABLE}.state  ;;
  }

  dimension: country {
    group_label: "Worker info"
    description: "Worker's country as per contract"
    type: string
    sql: ${TABLE}.country  ;;
  }

  dimension: zip_code {
    group_label: "Worker info"
    description: "Worker's zip code as per contract"
    type: string
    sql: ${TABLE}.zip  ;;
  }

  dimension: date_of_birth {
    group_label: "Worker info"
    description: "Worker's date of birth as per contract"
    type: string
    sql: ${TABLE}.dob  ;;
  }

  dimension: phone_number {
    group_label: "Worker info"
    description: "Worker's phone number as per contract"
    type: string
    sql: ${TABLE}.phone_number  ;;
  }

  dimension: job_title {
    group_label: "Contract info"
    description: "Worker's job title as per contract"
    type: string
    sql: ${TABLE}.job_title  ;;
  }

  dimension: salary {
    group_label: "Contract info"
    description: "Worker's salary as per contract"
    type: string
    sql: ${TABLE}.salary  ;;
  }

  dimension: salary_currency {
    group_label: "Contract info"
    description: "Worker's salary currency as per contract"
    type: string
    sql: ${TABLE}.salary_currency  ;;
  }

  dimension: employment_start_date {
    group_label: "Contract info"
    description: "Date the employment started"
    type: date
    sql: ${TABLE}.employment_start_date ;;
  }

  dimension: employment_end_date {
    group_label: "Contract info"
    description: "Date the employment ended"
    type: date
    sql: ${TABLE}.employment_end_date ;;
  }

  dimension: account_number_type {
    group_label: "Bank Data"
    description: "Worker's Type of account. Example: IBAN, account number"
    type: string
    sql: ${TABLE}.bank_information_account_number_type ;;
  }

  dimension: account_number {
    group_label: "Bank Data"
    description: "Worker's account number"
    type: string
    sql: ${TABLE}.bank_information_account_number ;;
  }

  dimension: bank_code_1_type {
    group_label: "Bank Data"
    description: "Worker's bank code 1 type. Example: sort code, swift, bic"
    type: string
    sql: ${TABLE}.bank_information_bank_code_1_type ;;
  }

  dimension: bank_code_1 {
    group_label: "Bank Data"
    description: "Worker's bank code 1 based on code 1 type"
    type: string
    sql: ${TABLE}.bank_information_bank_code_1 ;;
  }

  dimension: bank_code_2_type {
    group_label: "Bank Data"
    description: "Worker's bank code 2 type. Example: branch number, bank code"
    type: string
    sql: ${TABLE}.bank_information_bank_code_2_type ;;
  }

  dimension: bank_code_2 {
    group_label: "Bank Data"
    description: "Worker's bank code 2 based on code 2 type"
    type: string
    sql: ${TABLE}.bank_information_bank_code_2 ;;
  }

  dimension: bank_name {
    group_label: "Bank Data"
    description: "Worker's bank code 2 based on code 2 type"
    type: string
    sql: ${TABLE}.bank_information_bank_name ;;
  }

  dimension: bank_information_tax_id {
    group_label: "Bank Data"
    description: "Worker's Tax ID"
    type: string
    sql: ${TABLE}.bank_information_tax_id ;;
  }

  dimension: bank_information_tax_id_type {
    group_label: "Bank Data"
    description: "Worker's Tax ID type"
    type: string
    sql: ${TABLE}.bank_information_tax_id_type ;;
  }

  dimension: marital_status {
    group_label: "Worker info"
    description: "Worker's marital status"
    type: string
    sql: ${TABLE}.marital_status ;;
  }

  dimension: nationality {
    group_label: "Worker info"
    description: "Worker's nationality"
    type: string
    sql: ${TABLE}.nationality ;;
  }

  dimension_group: bank_info_updated_at {
    group_label: "Bank Data"
    description: "Timestamp when the contract's bank info was last updated"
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
    sql: ${TABLE}.bank_info_updated_at ;;
  }

  dimension: employee_personal_id {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.employee_personal_id ;;
    description: "Personal identification number of the employee"
  }

  dimension: employee_email {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.employee_email ;;
    description: "Email of the employee"
  }

  dimension: employee_address {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.employee_address ;;
    description: "Address of the employee"
  }

  dimension: sow_eor_employee_signature {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.sow_eor_employee_signature ;;
    description: "EOR employee signature on the SOW"
  }

  dimension: sow_client_signature {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.sow_client_signature ;;
    description: "Client signature on the SOW"
  }

  dimension: sow_actioner_email {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.sow_actioner_email ;;
    description: "Email address of the actioner on the SOW"
  }

  dimension: sow_eor_client_signature {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.sow_eor_client_signature ;;
    description: "EOR client signature on the SOW"
  }

  dimension: sow_requester_name {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.sow_requester_name ;;
    description: "Name of the requester on the SOW"
  }

  dimension: sow_requester_email {
    group_label: "EOR SOW info"
    type: string
    sql: ${TABLE}.sow_requester_email ;;
    description: "Email address of the requester on the SOW"
  }

  dimension: i9_sections_1_apartment {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_apartment ;;
    description: "Apartment number of an employee."
  }

  dimension: i9_sections_1_dob {
    group_label: "I9 info"
    type: date
    sql: ${TABLE}.i9_sections_1_dob ;;
    description: "Date of birth of an employee."
  }

  dimension: i9_sections_1_street {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_street ;;
    description: "Street of an employee."
  }

  dimension: i9_sections_1_preparer_or_translator_last_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_preparer_or_translator_last_name ;;
    description: "Last name of a preparer or a translator."
  }

  dimension: i9_sections_1_preparer_or_translator_first_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_preparer_or_translator_first_name ;;
    description: "First name of a preparer or a translator."
  }

  dimension: i9_sections_1_passport_number {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_passport_number ;;
    description: "Passport number of an employee."
  }

  dimension: i9_sections_1_middle_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_middle_name ;;
    description: "Middle name (first letter) of an employee."
  }

  dimension: i9_sections_1_first_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_first_name ;;
    description: "First name of an employee."
  }

  dimension: i9_sections_1_last_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_last_name ;;
    description: "Last name of an employee."
  }

  dimension: i9_sections_1_other_last_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_other_last_name ;;
    description: "Other last name of an employee."
  }

  dimension: i9_sections_1_email {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_email ;;
    description: "Email of an employee."
  }

  dimension: i9_sections_1_signature {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_signature ;;
    description: "Signature of an employee."
  }

  dimension: i9_sections_1_preparer_or_translator_address {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_preparer_or_translator_address ;;
    description: "Address c"
  }

  dimension: i9_sections_1_arn_uscis_number {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_arn_uscis_number ;;
    description: "Alien Registration Number - USCIS"
  }

  dimension: i9_sections_1_us_ssn {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_us_ssn ;;
    description: "Social security number (US)."
  }

  dimension: i9_sections_1_phone {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_phone ;;
    description: "Phone number of an employee."
  }

  dimension: i9_sections_1_i94_number {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_i94_number ;;
    description: "I94 number (US)."
  }

  dimension: i9_sections_1_preparer_or_translator_zip {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_1_preparer_or_translator_zip ;;
    description: "ZIP of a preparer or a translator."
  }

  dimension: i9_sections_2_representative_first_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_2_representative_first_name ;;
    description: "First name of representative on I9 section 2"
  }

  dimension: i9_sections_2_representative_last_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_2_representative_last_name ;;
    description: "Last name of representative on I9 section 2"
  }

  dimension: i9_sections_2_employee_first_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_2_employee_first_name ;;
    description: "First name of employee linked to I9 section 2"
  }

  dimension: i9_sections_2_employee_middle_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_2_employee_middle_name ;;
    description: "Middle name of employee linked to I9 section 2"
  }

  dimension: i9_sections_2_employee_last_name {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_2_employee_last_name ;;
    description: "Last name of employee linked to I9 section 2"
  }

  dimension: i9_sections_2_representative_zip {
    group_label: "I9 info"
    type: string
    sql: ${TABLE}.i9_sections_2_representative_zip ;;
    description: "ZIP code of representative on I9 section 2"
  }

  dimension: onboarding_invited_employee_email {
    group_label: "Contract info"
    type: string
    sql: ${TABLE}.onboarding_invited_employee_email ;;
    description: "Employee email when invited"
  }

  dimension: onboarding_cancellation_actioner_email {
    group_label: "Contract info"
    type: string
    sql: ${TABLE}.onboarding_cancellation_actioner_email ;;
    description: "Actioner email of onboarding cancellation"
  }

}

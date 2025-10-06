view: dim_employee_contract_additional_info {
  sql_table_name:
    -- if dev -- dev_analytics.eor.dim_employee_contract_additional_info
    -- if prod -- analytics.eor.dim_employee_contract_additional_info
    ;;

  drill_fields: [detail*]

  dimension: employee_contract_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."EMPLOYEE_CONTRACT_ID" ;;
  }

  dimension: additional_name {
    type: string
    sql: ${TABLE}."ADDITIONAL_NAME" ;;
  }

  dimension: employee_full_legal_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_FULL_LEGAL_NAME" ;;
  }

  dimension: age {
    type: string
    sql: ${TABLE}."AGE" ;;
  }

  dimension: capital_forming_benefits_exists {
    type: string
    sql: ${TABLE}."CAPITAL_FORMING_BENEFITS_EXISTS" ;;
  }

  dimension: child_tax_allowances {
    type: string
    sql: ${TABLE}."CHILD_TAX_ALLOWANCES" ;;
  }

  dimension: citizen_card_number {
    type: string
    sql: ${TABLE}."CITIZEN_CARD_NUMBER" ;;
  }

  dimension: citizen_card_validation_date {
    type: string
    sql: ${TABLE}."CITIZEN_CARD_VALIDATION_DATE" ;;
  }

  dimension: id {
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: cpr_social_security_number {
    type: string
    sql: ${TABLE}."CPR_SOCIAL_SECURITY_NUMBER" ;;
  }

  dimension: curp {
    type: string
    sql: ${TABLE}."CURP" ;;
  }

  dimension: deductions {
    type: string
    sql: ${TABLE}."DEDUCTIONS" ;;
  }

  dimension: denomination {
    type: string
    sql: ${TABLE}."DENOMINATION" ;;
  }

  dimension: dob {
    type: string
    sql: ${TABLE}."DOB" ;;
  }

  dimension: emergency_contact_email {
    type: string
    sql: ${TABLE}."EMERGENCY_CONTACT_EMAIL" ;;
  }

  dimension: emergency_contact_mobile {
    type: string
    sql: ${TABLE}."EMERGENCY_CONTACT_MOBILE" ;;
  }

  dimension: emergency_contact_name {
    type: string
    sql: ${TABLE}."EMERGENCY_CONTACT_NAME" ;;
  }

  dimension: emergency_contact_relationship {
    type: string
    sql: ${TABLE}."EMERGENCY_CONTACT_RELATIONSHIP" ;;
  }

  dimension: employee_address {
    type: string
    sql: ${TABLE}."EMPLOYEE_ADDRESS" ;;
  }

  dimension: employee_tier {
    type: string
    sql: ${TABLE}."EMPLOYEE_TIER" ;;
  }

  dimension: father_name {
    type: string
    sql: ${TABLE}."FATHER_NAME" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: full_employee_name {
    type: string
    sql: ${TABLE}."FULL_EMPLOYEE_NAME" ;;
  }

  dimension: gender {
    type: string
    sql: ${TABLE}."GENDER" ;;
  }

  dimension: id_issue_date {
    type: string
    sql: ${TABLE}."ID_ISSUE_DATE" ;;
  }

  dimension: id_issue_place {
    type: string
    sql: ${TABLE}."ID_ISSUE_PLACE" ;;
  }

  dimension: id_number {
    type: string
    sql: ${TABLE}."ID_NUMBER" ;;
  }

  dimension: id_type {
    type: string
    sql: ${TABLE}."ID_TYPE" ;;
  }

  dimension: id_validate_date {
    type: string
    sql: ${TABLE}."ID_VALIDATE_DATE" ;;
  }

  dimension: insurance_number {
    type: string
    sql: ${TABLE}."INSURANCE_NUMBER" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: level_of_education {
    type: string
    sql: ${TABLE}."LEVEL_OF_EDUCATION" ;;
  }

  dimension: level_of_training {
    type: string
    sql: ${TABLE}."LEVEL_OF_TRAINING" ;;
  }

  dimension: main_or_second_taxation {
    type: string
    sql: ${TABLE}."MAIN_OR_SECOND_TAXATION" ;;
}

  dimension: marital_status {
    type: string
    sql: ${TABLE}."MARITAL_STATUS" ;;
  }

  dimension: middle_name {
    type: string
    sql: ${TABLE}."MIDDLE_NAME" ;;
  }

  dimension: mother_last_name {
    type: string
    sql: ${TABLE}."MOTHER_LAST_NAME" ;;
  }

  dimension: mother_name {
    type: string
    sql: ${TABLE}."MOTHER_NAME" ;;
  }

  dimension: national_insurance_number {
    type: string
    sql: ${TABLE}."NATIONAL_INSURANCE_NUMBER" ;;
  }

  dimension: national_insurance_number_ben {
    type: string
    sql: coalesce(${TABLE}."NATIONAL_INSURANCE_NUMBER", ${TABLE}."TAX_PAYER_NUMBER", ${TABLE}."CPR_SOCIAL_SECURITY_NUMBER", ${TABLE}."CPR_SOCIAL_SECURITY_NUMBER", ${TABLE}."ID_NUMBER") ;;
  }

  dimension: nif {
    type: string
    sql: ${TABLE}."NIF" ;;
  }

  dimension: number_of_children_exemptions {
    type: string
    sql: ${TABLE}."NUMBER_OF_CHILDREN_EXEMPTIONS" ;;
  }

  dimension: occupation {
    type: string
    sql: ${TABLE}."OCCUPATION" ;;
  }

  dimension: passport_issue_date {
    type: string
    sql: ${TABLE}."PASSPORT_ISSUE_DATE" ;;
  }

  dimension: passport_issue_place {
    type: string
    sql: ${TABLE}."PASSPORT_ISSUE_PLACE" ;;
  }

  dimension: passport_number {
    type: string
    sql: ${TABLE}."PASSPORT_NUMBER" ;;
  }

  dimension: passport_validate_date {
    type: string
    sql: ${TABLE}."PASSPORT_VALIDATE_DATE" ;;
  }

  dimension: pesel_number {
    type: string
    sql: ${TABLE}."PESEL_NUMBER" ;;
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
  }

  dimension: place_of_birth {
    type: string
    sql: ${TABLE}."PLACE_OF_BIRTH" ;;
  }

  dimension: relationship_tiers {
    type: string
    sql: ${TABLE}."RELATIONSHIP_TIERS" ;;
  }

  dimension: rfc {
    type: string
    sql: ${TABLE}."RFC" ;;
  }

  dimension: signature_date {
    type: string
    sql: ${TABLE}."SIGNATURE_DATE" ;;
  }

  dimension: signature_text {
    type: string
    sql: ${TABLE}."SIGNATURE_TEXT" ;;
  }

  dimension: social_insurance {
    type: string
    sql: ${TABLE}."SOCIAL_INSURANCE" ;;
  }

  dimension: social_security {
    type: string
    sql: ${TABLE}."SOCIAL_SECURITY" ;;
  }

  dimension: ssin {
    type: string
    sql: ${TABLE}."SSIN" ;;
  }

  dimension: state_insurer {
    type: string
    sql: ${TABLE}."STATE_INSURER" ;;
  }

  dimension: tax_class {
    type: string
    sql: ${TABLE}."TAX_CLASS" ;;
  }

  dimension: tax_id {
    type: string
    sql: ${TABLE}."TAX_ID" ;;
  }

  dimension: tax_payer_number {
    type: string
    sql: ${TABLE}."TAX_PAYER_NUMBER" ;;
  }

  dimension: cpf_number {
    type: string
    sql: ${TABLE}."CPF_NUMBER" ;;
  }

  dimension: vwl_amount {
    type: string
    sql: ${TABLE}."VWL_AMOUNT" ;;
  }

  dimension: vwl_bic {
    type: string
    sql: ${TABLE}."VWL_BIC" ;;
  }

  dimension: vwl_contractnumber {
    type: string
    sql: ${TABLE}."VWL_CONTRACTNUMBER" ;;
  }

  dimension: vwl_iban {
    type: string
    sql: ${TABLE}."VWL_IBAN" ;;
  }

  dimension: vwl_recipient {
    type: string
    sql: ${TABLE}."VWL_RECIPIENT" ;;
  }

  dimension: vwl_since {
    type: string
    sql: ${TABLE}."VWL_SINCE" ;;
  }

  dimension: obtain_30pct_ruling_subject {
    type: string
    sql: ${TABLE}."OBTAIN_30PCT_RULING_SUBJECT" ;;
  }

  dimension: pan_card_number {
    type:  string
    group_label: "India Specific fields"
    sql: ${TABLE}."PAN_CARD_NUMBER" ;;
  }

  dimension: adhar_card_number {
    type:  string
    group_label: "India Specific fields"
    sql: ${TABLE}."ADHAR_CARD_NUMBER";;
  }

  dimension: uan_number {
    type:  string
    group_label: "India Specific fields"
    sql: ${TABLE}."UAN_NUMBER";;
  }

  dimension: resume_degree {
    type:  string
    group_label: "Portugal Specific fields"
    sql: ${TABLE}."RESUME_DEGREE";;
  }

  dimension: education_area {
    type:  string
    group_label: "Portugal Specific fields"
    sql: ${TABLE}."EDUCATION_AREA";;
  }

  dimension: household_constitution {
    type:  string
    group_label: "Portugal Specific fields"
    sql: ${TABLE}."HOUSEHOLD_CONSTITUTION";;
  }

  dimension: number_of_children {
    type:  string
    group_label: "Portugal Specific fields"
    sql: ${TABLE}."NUMBER_OF_CHILDREN";;
  }

  dimension: ahv_number {
    type:  string
    group_label: "Switzerland Specific fields"
    sql: ${TABLE}."AHV_NUMBER";;
  }

  dimension: ppsn {
    type:  string
    group_label: "Ireland Specific fields"
    sql: ${TABLE}."PPSN";;
    description: "Ireland-specific - Personal Public Service Number (PPSN)"
  }

  dimension: years_in_same_position {
    type: string
    label: "Years of Experience"
    group_label: "Austria Specific fields"
    sql: ${TABLE}.years_in_same_position ;;
    description: "Provided manually by the employee: number of years worked in a similar job (ie. years of experience)"
  }

  dimension: bsn {
    type: string
    label: "BSN (Citizen Service Number)"
    group_label: "the Netherlands Specific fields"
    sql: ${TABLE}.bsn ;;
    description: "BSN (Citizen Service Number)"
  }

  dimension: has_medical_disability {
    type: string
    label: "Has Medical Disability"
    group_label: "Spain Specific fields"
    sql: ${TABLE}.has_medical_disability ;;
    description: "Spain-specific field indicating the presence of Medical Disability"
  }

  dimension: has_opted_in_spain_medical_check {
    type: yesno
    group_label: "Spain Specific fields"
    description: "Flag indicating if employee opted-in medical check in the Spain Medical Check fillable template. If null, contract never had to fill this form."
    sql: ${TABLE}.has_opted_in_spain_medical_check ;;

  }

  dimension: irpf {
    type: string
    group_label: "Spain Specific fields"
    description: "Spain Specific field for the choice of type of irpf to be applied"
    sql: ${TABLE}.irpf_spain;;

  }

  dimension: has_tax_relief_questionnaire {
    type: yesno
    group_label: "Poland Specific fields"
    description: "Poland Specific field to state if the client has submitted the copyright tax relief questionnaire when creating the contract"
    sql: ${TABLE}.has_tax_relief_questionnaire;;

  }

  dimension: tax_relief_status {
    type: string
    group_label: "Poland Specific fields"
    description: "Poland Specific field for the status of the copyright tax relief questionnaire"
    sql: ${TABLE}.tax_relief_status;;

  }

  dimension: tax_relief_tax_percentage {
    type: string
    group_label: "Poland Specific fields"
    description: "Poland Specific field for the percentage that will be applied for copyright tax relief to the employee"
    sql: ${TABLE}.tax_relief_tax_percentage;;

  }


  dimension: ca_sin_expiry_date {
    type: string
    group_label: "Canada Specific fields"
    description: "Expiry Date of Social Insurance Number (SIN) for Canadian EOR Employees"
    sql: ${TABLE}."CA_SIN_EXPIRY_DATE" ;;
  }

  dimension: has_health_insurance_provider {
    type: string
    group_label: "Argentina Specific fields"
    description: "Flag (T/F) linked to the additional details question - Do you have a health insurance provider?"
    sql: ${TABLE}.has_health_insurance_provider ;;
  }

  dimension: codem_number {
    type: string
    group_label: "Argentina Specific fields"
    description: "CODEM number refers to a specific identification number associated with the Obra Social CODEM in Argentina"
    sql: ${TABLE}.codem_number ;;
  }

  dimension: salary_account_in_uruguay_status {
    type: string
    group_label: "Argentina Specific fields"
    description: "Field linked to the additional details question: Will you require a salary account in Uruguay or do you have a personal one?"
    sql: ${TABLE}.salary_account_in_uruguay_status ;;
  }

  dimension: fiscal_residency_moved_on {
    type: string
    group_label: "Italy Specific fields"
    sql: ${TABLE}.fiscal_residency_moved_on ;;
    description: "Italy-specific - Date when Fiscal residency was moved"
  }

  dimension: is_eligible_for_impats_tax_application {
    type: string
    group_label: "Italy Specific fields"
    sql: ${TABLE}.is_eligible_for_impats_tax_application ;;
    description: "Italy-specific - Flag indicating if employee is eligible for Impats tax application"
  }

  dimension: impats_tax_application_start_year {
    type: string
    group_label: "Italy Specific fields"
    sql: ${TABLE}.impats_tax_application_start_year ;;
    description: "Italy-specific - Start year of Impats tax"
  }

  dimension: impats_tax_application_end_year {
    type: string
    group_label: "Italy Specific fields"
    sql: ${TABLE}.impats_tax_application_end_year ;;
    description: "Italy-specific - End year of Impats tax"
  }

  dimension: NPS_CCD2 {
    type: string
    group_label: "India Specific fields"
    sql: ${TABLE}.nps_ccd2 ;;
    description: "India-specific - Benefit offered as part of the National Pension Scheme"
  }

  dimension: is_bav_transfer_requested {
    type: yesno
    group_label: "Germany Specific fields"
    sql: ${TABLE}.is_bav_transfer_requested ;;
    description: "Germany-specific - Flags if employee requested to transfer their current BAV (pension option) to Deel"
  }

  dimension: is_tax_info_auto_approved {
    type: yesno
    sql: ${TABLE}.is_tax_info_auto_approved ;;
    description: "Flag indicating if tax info auto-approval is enabled for payroll"
  }

  dimension: first_name_katakana {
    type: string
    sql: ${TABLE}.first_name_katakana ;;
  }

  dimension: middle_name_katakana {
    type: string
    sql: ${TABLE}.middle_name_katakana ;;
  }

  dimension: last_name_katakana {
    type: string
    sql: ${TABLE}.last_name_katakana ;;
  }

  dimension: full_name_katakana {
    type: string
    sql: CONCAT(COALESCE(${TABLE}.first_name_katakana,''),' ', iff(${TABLE}.middle_name_katakana is null,'',CONCAT(${TABLE}.middle_name_katakana,' ')), COALESCE(${TABLE}.last_name_katakana,'')) ;;
  }

  ####### MEASURES ##########

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      employee_contract_id
    ]
  }
}

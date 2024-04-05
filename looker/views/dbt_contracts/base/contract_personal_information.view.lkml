view: contract_personal_information {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_contracts.contract_personal_information
    -- if prod -- analytics.dbt_contracts.contract_personal_information
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Luiza Milene
  ## Cretion Date: 2023-11-10
  ## Objective: This view shows personal information at contract level. This data is mostly used by benefits team for
  ## operational purposes (send reports to benefits providers) and will replace old sources used by benefit reporting
  ## as of now the scope of this table is EOR and GP contracts
  ## dev owner is Diego Segovia

  ##################
  #---DIMENSIONS---#
  ##################

  dimension: contract_id {
    description:"Unique identifier of table"
    primary_key: yes
    type: string
    sql: ${TABLE}.contract_id  ;;
  }

  dimension: employee_id {
    description:"Unique employee identifier"
    type: string
    sql: ${TABLE}.employee_id  ;;
  }

  dimension: employee_oid {
    description:"Unique employee identifier"
    type: string
    sql: ${TABLE}.employee_oid  ;;
  }

  dimension: contract_type {
    description:"This is a mix of contract types and subtypes"
    type: string
    sql: ${TABLE}.contract_type  ;;
  }

  dimension: first_name {
    description:"First name of worker"
    type: string
    sql: ${TABLE}.first_name  ;;
  }

  dimension: last_name {
    description:"Last name of worker"
    type: string
    sql: ${TABLE}.last_name  ;;
  }

  dimension: bank_information_full_name {
    description:"Full name of worker from bank details"
    type: string
    sql: ${TABLE}.bank_information_full_name  ;;
  }

  dimension: name_chinese {
    description: "Full name of worker in chinese from additional details"
    type: string
    sql: ${TABLE}.name_chinese ;;
  }

  dimension: gender {
    description:"Gender of worker"
    type: string
    sql: ${TABLE}.gender  ;;
  }

  dimension: social_security_number {
    description:"Worker's social security number"
    type: string
    sql: ${TABLE}.ssn  ;;
  }

  dimension: passport_number {
    description:"Worker's passport number"
    type: string
    sql: ${TABLE}.passport_number  ;;
  }

  dimension: passport_validity_date {
    description:"Worker's passport validity date"
    type: date
    sql: ${TABLE}.passport_validity_date  ;;
  }

  dimension: id_number {
    description: "Worker's ID number"
    type: string
    sql: ${TABLE}.id_number  ;;
  }

  dimension: id_validity_date {
    description:"Worker's ID validity date"
    type: date
    sql: ${TABLE}.id_validity_date  ;;
  }

  dimension: email {
    description:"Worker's email"
    type: string
    sql: ${TABLE}.email  ;;
  }

  dimension: street {
    description:"Worker's street as per contract"
    type: string
    sql: ${TABLE}.street  ;;
  }

  dimension: city {
    description:"Worker's city as per contract"
    type: string
    sql: ${TABLE}.city  ;;
  }

  dimension: state {
    description:"Worker's state as per contract"
    type: string
    sql: ${TABLE}.state  ;;
  }

  dimension: country {
    description:"Worker's country as per contract"
    type: string
    sql: ${TABLE}.country  ;;
  }

  dimension: zip_code {
    description:"Worker's zip code as per contract"
    type: string
    sql: ${TABLE}.zip  ;;
  }

  dimension: date_of_birth {
    description:"Worker's date of birth as per contract"
    type: string
    sql: ${TABLE}.dob  ;;
  }

  dimension: phone_number {
    description:"Worker's phone number as per contract"
    type: string
    sql: ${TABLE}.phone_number  ;;
  }

  dimension: job_title {
    description:"Worker's job title as per contract"
    type: string
    sql: ${TABLE}.job_title  ;;
  }

  dimension: salary {
    description:"Worker's salary as per contract"
    type: string
    sql: ${TABLE}.salary  ;;
  }

  dimension: salary_currency {
    description:"Worker's salary currency as per contract"
    type: string
    sql: ${TABLE}.salary_currency  ;;
  }

  dimension: employment_start_date {
    description:"Date the employment started"
    type: date
    sql: ${TABLE}.employment_start_date ;;
  }

  dimension: employment_end_date {
    description:"Date the employment ended"
    type: date
    sql: ${TABLE}.employment_end_date ;;
  }

  dimension: account_number_type {
    description:"Worker's Type of account. Example: IBAN, account number"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_account_number_type ;;
  }

  dimension: account_number {
    description:"Worker's account number"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_account_number ;;
  }

  dimension: bank_code_1_type {
    description:"Worker's bank code 1 type. Example: sort code, swift, bic"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_bank_code_1_type ;;
  }

  dimension: bank_code_1 {
    description:"Worker's bank code 1 based on code 1 type"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_bank_code_1 ;;
  }

  dimension: bank_code_2_type {
    description:"Worker's bank code 2 type. Example: branch number, bank code"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_bank_code_2_type ;;
  }

  dimension: bank_code_2 {
    description:"Worker's bank code 2 based on code 2 type"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_bank_code_2 ;;
  }

  dimension: bank_name {
    description:"Worker's bank code 2 based on code 2 type"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_bank_name ;;
  }

  dimension: bank_information_tax_id {
    description:"Worker's Tax ID"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_tax_id ;;
  }

  dimension: bank_information_tax_id_type {
    description:"Worker's Tax ID type"
    group_label: "Bank Data"
    type: string
    sql: ${TABLE}.bank_information_tax_id_type ;;
  }

  dimension: marital_status {
    description: "Worker's marital status"
    type: string
    sql: ${TABLE}.marital_status ;;
  }

  dimension: nationality {
    description: "Worker's nationality"
    type: string
    sql: ${TABLE}.nationality ;;
  }

  dimension_group: bank_info_updated_at {
    description:"Timestamp when the contract's bank info was last updated"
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

}

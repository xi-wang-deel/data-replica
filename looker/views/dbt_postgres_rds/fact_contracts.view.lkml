view: fact_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_contracts.dim_contracts
    -- if prod -- analytics.dbt_contracts.dim_contracts
    ;;

    dimension: contract_id {
      group_label: "Contract Info"
      type: number
      primary_key: yes
      sql: ${TABLE}."CONTRACT_ID" ;;
      description: "Numerical contract ID from Deel platform"
    }

    dimension: client_profile_id {
      group_label: "Client"
      type: number
      sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
      description: "Client profile ID"
    }

    dimension: worker_profile_id {
      group_label: "Worker"
      type: number
      sql: ${TABLE}."WORKER_PROFILE_ID" ;;
      description: "Profile ID in the profile table"
    }

    dimension: hris_profile_id {
      group_label: "Worker"
      type: number
      sql: ${TABLE}."HRIS_PROFILE_ID" ;;
      description: "Reference to profile on hris_profiles table"
    }

    dimension: client_legal_entity_id {
      group_label: "Client"
      type: number
      sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
      description: "Client legal entity ID"
    }

    dimension: creator_profile_id {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."CREATOR_PROFILE_ID" ;;
      description: "Contract creator profile ID"
    }

    dimension: is_active_now {
      group_label: "Contract Info"
      description: "Shows whether the contract is active atm. Deel internal eors are also included"
      type: yesno
      sql: ${TABLE}."IS_ACTIVE_NOW" ;;
    }

    dimension_group: activated {
      group_label: "Contract Info"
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
      sql: CAST(${TABLE}."ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
      description: "Timestamp where the contract becomes active (activation logic is different for each contract type)"
    }

    dimension_group: deactivated {
      group_label: "Contract Info"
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
      sql: CAST(${TABLE}."DEACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
      description: "Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)"
    }

    dimension: is_shielded {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."IS_SHIELDED" ;;
      description: "Boolean flag to identify if contract is shielded"
    }

    dimension: is_premium {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."IS_PREMIUM" ;;
      description: "Boolean flag to identify if contract is premium"
    }

    dimension: has_work_visa {
      group_label: "EOR specific"
      type: yesno
      sql: ${TABLE}."EOR_HAS_WORK_VISA" ;;
      description: "Boolean flag to identify if worker has work visa from contract object"
    }

    dimension: has_misclassification_signal {
      type: yesno
      description: "Boolean returns true if hris profile has a misclassification_assessment"
      sql: ${TABLE}."IC_HAS_MISCLASSIFICATION_SIGNAL" ;;
    }


    dimension: has_mobility_management_fee_subscription {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."has_mobility_management_fee_subscription" ;;
      description: "Indicates if a contract has a subscription in mobility.subscriptions"
    }

    dimension: team_id {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."TEAM_ID" ;;
      description: "Team ID"
    }

    dimension: eor_team_id {
      group_label: "EOR specific"
      type: number
      sql: ${TABLE}."EOR_TEAM_ID" ;;
      description: "EOR Team ID"
    }

    dimension: organization_id {
      group_label: "Organization"
      type: number
      sql: ${TABLE}."ORGANIZATION_ID" ;;
      description: "Related id to organization table"
    }


    dimension: template_id {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."TEMPLATE_ID" ;;
      description: "Contract template ID"
    }

    dimension: job_title_id {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."JOB_TITLE_ID" ;;
      description: "Job title ID"
    }

    dimension: seniority_id {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."SENIORITY_ID" ;;
      description: "Seniority ID"
    }

    dimension: contract_oid {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."CONTRACT_OID" ;;
      description: "Hashed ID for the contract, used on Deel Platform."
    }

    dimension: shield_msa_contract_id {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."SHIELD_MSA_CONTRACT_ID" ;;
      description: "Id of the MSA contract"
    }

    dimension: admin_dash_link {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."ADMIN_DASH_LINK";;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
      description: "Contract admin dashboard link"
    }

    dimension: name {
      group_label: "Contract Info"
      type: string
      sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}."NAME", 224)
          else ${TABLE}."NAME"
        end ;;
      description: "Contract(or) Name"
    }

    dimension_group: latest_misclassification_signal_created_at {
      type: time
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
      sql: CAST(${TABLE}."IC_LATEST_MISCLASSIFICATION_ASSESSMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
    }

    dimension: people_list_status {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."PEOPLE_LIST_STATUS" ;;
      description: "This is the App status in the People List for this profile / contract combination."
    }

    dimension: state {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."STATE" ;;
      description: "Country state (location) of the contract"
    }

    dimension: job_title_name {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."JOB_TITLE_NAME" ;;
      description: "Name of the contract's job title"
    }

    dimension: seniority_level {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."SENIORITY_LEVEL" ;;
      description: "Job seniority level"
    }

    dimension: seniority_name {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."SENIORITY_NAME" ;;
      description: "Job seniority name"
    }

    dimension: contract_type {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."CONTRACT_TYPE" ;;
      description: "Type of contract (payg tasks, time based, etc.)"
    }

    dimension: contract_type_group {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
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

    dimension: contract_type_main {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
      description: "Main contract type:
      1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
      2. EOR
      3. GP
      4. HRIS
      5. PEO"
    }

    dimension: contract_label {
      group_label: "Contract Info"
      type: string
      description: "Label for contract being of type EOR, Contractor, or Other"
      sql:
      case
        when ${TABLE}."CONTRACT_TYPE" in ('eor')
          then 'eor'
        when ${TABLE}."CONTRACT_TYPE" in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks')
          then 'contractor'
        else 'other' end;;
    }

    dimension_group: completed_at {
      group_label: "Contract Info"
      type: time
      sql: ${TABLE}."ACTUAL_END_DATE" ;;
      description: "Date of (actual) contract completion"
    }

    dimension_group: completion_date {
      group_label: "Contract Info"
      type: time
      sql: ${TABLE}."EXPECTED_END_DATE" ;;
      description: "Date of (estimated) contract completion"
    }

    dimension_group: termination_end_date {
      group_label: "Contract Info"
      type: time
      sql: ${TABLE}."TERMINATION_END_DATE" ;;
      description: "Actual end date associated with the termination object for the contract"
    }

    dimension_group: effective_date {
      group_label: "Contract Info"
      type: time
      sql: ${TABLE}."EFFECTIVE_DATE" ;;
      description: "Date when contract becomes effective (start date)"
    }

    dimension_group: client_signed {
      group_label: "Contract Info"
      type: time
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
      sql: CAST(${TABLE}."CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
      description: "Client signature date"
    }

    dimension_group: contractor_signed {
      group_label: "Contract Info"
      type: time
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
      sql: CAST(${TABLE}."WORKER_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
      description: "Contractor signature date"
    }

    dimension: first_sign {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."FIRST_SIGN" ;;
      description: "First party to sign contract (client/contractor)"
    }

    dimension: status {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."STATUS" ;;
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

    dimension: currency {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."COMPENSATION_CURRENCY" ;;
      description: "Payment currency of the contract"
    }

    dimension: country {
      group_label: "Contract Info"
      map_layer_name: countries
      type: string
      sql: ${TABLE}."COUNTRY" ;;
      description: "Contract country"
    }

    dimension: timezone {
      group_label: "Contract Info"
      type: string
      sql: CASE
          WHEN ${TABLE}."TIMEZONE" = 'Africa/Casablanca' THEN 'Etc/GMT-1'
          WHEN ${TABLE}."TIMEZONE" = 'Europe/Saratov' THEN 'Etc/GMT-4'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Atyrau' THEN 'Etc/GMT-5'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Qostanay' THEN 'Etc/GMT-6'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Yangon' THEN 'Asia/Rangoon'
          WHEN ${TABLE}."TIMEZONE" = 'Asia/Famagusta' THEN 'Asia/Nicosia'
          WHEN ${TABLE}."TIMEZONE" = 'America/Nuuk' THEN 'America/Godthab'
          WHEN ${TABLE}."TIMEZONE" = 'America/Punta_Arenas' THEN 'America/Santiago'
          ELSE ${TABLE}."TIMEZONE" END
          ;;
      description: "Contract timezone"
    }

    # dimension_group: termination_notice_date {
    #   type: time
    #   timeframes: [
    #     raw,
    #     time,
    #     date,
    #     week,
    #     month,
    #     quarter,
    #     year,
    #     hour_of_day,
    #     day_of_week
    #   ]
    #   sql: ${TABLE}."TERMINATION_NOTICE_DATE" ;;
    # }

    dimension: termination_notice_days {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."TERMINATION_NOTICE_DAYS" ;;
      description: "Amount of days for notice before termination"
    }

    dimension: withholding_tax_percentage {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."IC_WITHHOLDING_TAX_PERCENTAGE" ;;
      description: "Withholding tax rate for the contract"
    }

    dimension: hiring_objective {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."HIRING_OBJECTIVE" ;;
      description: "Reason for hiring the given IC contract"
    }

    dimension: hiring_objective_details {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."HIRING_OBJECTIVE_DETAILS" ;;
      description: "Extended details on the reason for hiring the given IC contract (nullable field)"
    }

    dimension: invited_client_email {
      group_label: "Client"
      type: string
      sql: ${TABLE}."INVITED_CLIENT_EMAIL" ;;
      description: "Client email when sending invitation"
    }

    dimension: client_country_id {
      group_label: "Client"
      type: number
      sql: ${TABLE}.client_country_id ;;
      description: "Numeric ID of the client country"
    }

    dimension: client_country {
      group_label: "Client"
      type: string
      sql: ${TABLE}.client_country ;;
      description: "2 letter client country code"
    }

    dimension: client_country_full_name {
      group_label: "Client"
      type: string
      sql: ${TABLE}.client_country_full_name ;;
      description: "Full name of the client country"
    }

    dimension: client_deel_region {
      group_label: "Client"
      type: string
      sql: ${TABLE}.client_deel_region ;;
      description: "Region the client country is in, as defined by the RevOps team"
    }

    dimension: client_sub_region {
      group_label: "Client"
      type: string
      sql: ${TABLE}.client_sub_region ;;
      description: "Sub-region the client country is in, as defined by the RevOps team"
    }

    dimension_group: ic_client_invited_at {
      group_label: "Contract Info"
      type: time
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
      sql: CAST(${TABLE}."IC_CLIENT_INVITED_AT" AS TIMESTAMP_NTZ) ;;
      description: "Timestamp of the last invitation sent by the creator of the contract (contractor) to the other signing party (client)"
    }

    dimension: note {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."NOTE" ;;
      description: "Note attached to contract"
    }

    dimension: who_reports {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."WHO_REPORTS" ;;
      description: "Flag to identify who is allowed to submit work"
    }

    dimension: invited_contractor_email {
      group_label: "Contract Info"
      type: string
      sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}."INVITED_WORKER_EMAIL", 224)
          else ${TABLE}."INVITED_WORKER_EMAIL"
        end
       ;;
      description: "Contractor email when sending invitation"
    }

    dimension_group: ic_contractor_invited_at {
      group_label: "Contract Info"
      type: time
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
      sql: CAST(${TABLE}."IC_CONTRACTOR_INVITED_AT" AS TIMESTAMP_NTZ) ;;
      description: "Timestamp of the last invitation sent by the creator of the contract (client) to the other signing party (contractor)"
    }

    dimension: invited_employee_or_contractor_email {
      group_label: "Contract Info"
      type: string
      sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}."INVITED_WORKER_EMAIL", 224)
          else ${TABLE}."INVITED_WORKER_EMAIL"
        end
       ;;
      description: "Contractor email when sending invitation"
    }

    dimension: worker_name {
      group_label: "Worker"
      type: string
      sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}."WORKER_NAME", 224)
          else ${TABLE}."WORKER_NAME"
        end
       ;;
      description: "Name of the employee or contractor"
    }

    dimension: is_contractor_invited {
      group_label: "Contract Info"
      type: yesno
      sql: ${TABLE}."IS_WORKER_INVITED" ;;
      description: "Boolean flag to identify if contractor invitation has been sent"
    }

    dimension: is_paid_outside_of_deel {
      group_label: "Contract Info"
      type: yesno
      sql: ${TABLE}."IC_IS_PAID_OUTSIDE_OF_DEEL" ;;
      description: "Boolean flag to indicate that contractor is paid through external payment provider"
    }

    dimension: is_latest_contract_for_worker {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."IS_LATEST_CONTRACT_FOR_WORKER" ;;
      description: "Boolean flag (true/false) to identify if contract is latest contract"
    }

    dimension: description {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."DESCRIPTION" ;;
      description: "detailed explanation termination reason"
    }

    dimension: special_clause {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."IC_SPECIAL_CLAUSE" ;;
      description: "Special Clauses description"
    }

    dimension: client_signature {
      group_label: "Client"
      type: string
      sql: ${TABLE}."CLIENT_SIGNATURE" ;;
      description: "Client signature"
    }

    dimension: pdf {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."PDF" ;;
      description: "Contract PDF"
    }

    dimension: attachment {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."IC_ATTACHMENT" ;;
      description: "Contract attachments"
    }

    dimension_group: additional_information_reviewed_at {
      group_label: "Contract Info"
      type: time
      sql: ${TABLE}."EOR_EMPLOYEE_ADDITIONAL_INFORMATION_REVIEWED_AT" ;;
      description: "Date when additional information was reviewed"
    }

    dimension: contractor_signature {
      group_label: "Contract Info"
      type: string
      sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}."WORKER_SIGNATURE", 224)
          else ${TABLE}."WORKER_SIGNATURE"
        end
       ;;
      description: "Contractor signature"
    }

    dimension: is_main_income {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."IC_IS_MAIN_INCOME" ;;
      description: "Boolean flag to identify if contract is main income of contractor."
    }

    dimension: country_specific_check_items_done {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."EOR_COUNTRY_SPECIFIC_CHECK_ITEMS_DONE" ;;
      description: "Boolean flag to identify if contract has completed country specific items"
    }

    dimension_group: created_at {
      group_label: "Contract Info"
      type: time
      sql: ${TABLE}."CREATED_AT" ;;
      description: "Date of contract creation"
    }

    dimension_group: updated_at {
      group_label: "Contract Info"
      type: time
      sql: ${TABLE}."UPDATED_AT" ;;
      description: "Date of contract update"
    }

    dimension: new_or_renewal_payment {
      type: string
      sql: ${TABLE}."NEW_OR_RENEWAL_PAYMENT" ;;
      description: "Shows the status of the payment, whether it is a new or a renewal"
    }

    dimension: termination_notice_days_group {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."TERMINATION_NOTICE_DAYS_GROUP" ;;
      description: "Bucket for which the contract's termination notice days fits into"
    }

    dimension: time_to_countersign {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."TIME_TO_COUNTERSIGN" ;;
      description: "Time elapsed to countersign contract"
    }

    dimension: days_to_start {
      group_label: "Contract Info"
      type: number
      sql: ${TABLE}."DAYS_TO_EFFECTIVE" ;;
      description: "Days until contract effective date"
    }

    dimension: days_to_start_bucket {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."DAYS_TO_EFFECTIVE_BUCKET" ;;
      description: "Distribution bucket for days until contract effective date"
    }

    dimension_group: first_payment {
      group_label: "Payments / Salary"
      type: time
      sql: ${TABLE}."FIRST_PAYMENT_AT" ;;
      description: "Contract's first payment date"
    }

    dimension_group: last_payment {
      group_label: "Payments / Salary"
      type: time
      sql: ${TABLE}."LAST_PAYMENT_AT" ;;
      description: "Last payment date for the contract"
    }

    dimension_group: next_payment_due {
      group_label: "Payments / Salary"
      type: time
      sql: ${TABLE}."NEXT_PAYMENT_DUE_AT" ;;
      description: "Contract's next payment due date"
    }

    dimension: payment_cycle_status {
      group_label: "Payments / Salary"
      type: string
      sql: ${TABLE}."PAYMENT_CYCLE_STATUS" ;;
      description: "Contract's payment cycle status"
    }

    dimension: is_salary_insight_match {
      group_label: "Payments / Salary"
      type: string
      sql: ${TABLE}."IS_SALARY_INSIGHT_MATCH" ;;
      description: "Boolean flag to identify if contract is match for salary insights product"
    }

    dimension: confidence {
      group_label: "Payments / Salary"
      type: string
      sql: ${TABLE}."CONFIDENCE" ;;
      description: "Confidence level from salaryinsights table"
    }

    dimension: payment_cycle_scale {
      group_label: "Payments / Salary"
      type: string
      sql: ${TABLE}."PAYMENT_CYCLE_SCALE" ;;
      description: "Cycle scale from work statements"
    }

    dimension_group: last_status_updated {
      group_label: "Contract Info"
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
      sql: CAST(${TABLE}."LAST_STATUS_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
      description: "Date of the last status update."
    }

    dimension_group: start_date {
      group_label: "Contract Info"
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
      sql: CAST(${TABLE}."START_DATE" AS TIMESTAMP_NTZ) ;;
      description: "Contract start date"
    }

    dimension: eor_start_date_buffer {
      group_label: "EOR specific"
      type: number
      sql: ${TABLE}."EOR_START_DATE_BUFFER" ;;
      description: "Buffer for start date of eor employee"
    }

    dimension: current_tags {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."CURRENT_TAGS"::text ;;
      description: "Name from the tags object"
    }

    dimension: national_register_number {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."NATIONAL_REGISTER_NUMBER";;
      description: "Worker national ID number"
    }

    dimension: has_pending_work_statement {
      group_label: "Payments / Salary"
      type: yesno
      sql: ${TABLE}."HAS_PENDING_WS" ;;
      description: "Boolean flag to identify if the contract has pending work statement"
    }

    dimension: is_w9_tax_form_required {
      group_label: "Contract Info"
      type: yesno
      sql: ${TABLE}."IC_IS_W9_TAX_FORM_REQUIRED" ;;
      description: "Boolean flag to identify if w9 tax form is required"
    }

    dimension: has_w9_tax_form_uploaded {
      group_label: "Contract Info"
      type: yesno
      sql: ${TABLE}."IC_HAS_W9_TAX_FORM_UPLOADED" ;;
      description: "Boolean flag to identify if w9 tax form is uploaded"
    }

    dimension: is_eligible_for_advance {
      group_label: "Worker"
      type: yesno
      sql: ${TABLE}.is_eligible_for_advance ;;
      description: "True if contractor is eligible for deel advance"
    }

    dimension: has_nda_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_NDA_ACTIVE" ;;
      description: "Shows whether there is any ndas active related to this contract"
    }

    dimension: has_dpa_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_DPA_ACTIVE" ;;
      description: "Shows whether there is any dpa active related to this contracte"
    }

    dimension: has_hofy_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_HOFY_ACTIVE" ;;
      description: "TShows whether there is any hofy equipment active related to this contract"
    }

    dimension: has_provided_equipment_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}.has_provided_equipment_active ;;
      description: "Shows whether there is any active provided equipment related to this contract"
    }

    dimension: is_hourly {
      group_label: "Contract Info"
      type: yesno
      sql: ${TABLE}.is_hourly_compensation ;;
      description: "Shows whether the contract is an hourly (time tracking) contract."
    }

    dimension: has_travel_insurance_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_TRAVEL_INSURANCE_ACTIVE" ;;
      description: "Shows whether there is any travel_insurance active related to this contract"
    }

    dimension: has_wewwork_active {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_WEWORK_ACTIVE" ;;
      description: "Shows whether there is any wework access active related to this contract"
    }

    dimension: was_mass_upload {
      group_label: "Contract Info"
      type: yesno
      sql: ${TABLE}."WAS_IN_MASS_UPLOAD" ;;
      description: "True if the contract was created using the mass upload tool from the add people page"
    }

    dimension: has_background_check {
      group_label: "Addon/Feature"
      type: yesno
      sql: ${TABLE}."HAS_BACKGROUND_CHECK" ;;
      description: "True if the contract is associated with a background check"
    }

    dimension: custom_template_id {
      group_label: "Contract Info"
      type: number
      description: "ID of the custom templated used to create the contract"
      sql: ${TABLE}."CUSTOM_TEMPLATE_ID" ;;
    }

    dimension: created_date_category {
      group_label: "Contract Info"
      type: string
      sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
      description: "Category for contract creation date (created in the last 30 days or +30 days ago)"
    }

    dimension_group: start {
      group_label: "Contract Info"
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
      sql: CAST(${TABLE}."START_DATE" AS TIMESTAMP_NTZ) ;;
      description: "Date of contract start."
    }

  dimension: account_csm_segment {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.account_csm_segment ;;
    description: "Classification of the account for CS purposes"
  }

  dimension: account_id {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Vitally's unique ID for the account"
  }

  dimension: account_name {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.account_name ;;
    description: "Name of an account in Salesforce"
  }

  dimension: account_owner_manager_name {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.account_owner_manager_name ;;
    description: "The user's name"
  }

  dimension: client_company_country {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_company_country ;;
    description: "The country of the client company"
  }

  dimension_group: client_created_at {
    group_label: "Client"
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
    sql: ${TABLE}.client_created_at ;;
    description: "Timestamp for when the client profile was created"
  }

  dimension: client_domain {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_domain ;;
    description: "Client email domain"
  }

  dimension: client_email {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_email ;;
    description: "user email address (not being used anymore)"
  }

  dimension_group: client_email_onboarded_at {
    group_label: "Client"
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
    sql: ${TABLE}.client_email_onboarded_at ;;
    description: "Date when an email started to use the platform or was deemed Onboarded"
  }

  dimension: client_job_title {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_job_title ;;
    description: "Client job title"
  }

  dimension: client_kyc {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_kyc ;;
    description: "Client Know Your Customer status"
  }

  dimension: client_legal_company_name {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_legal_company_name ;;
    description: "Client legal company name"
  }

  dimension: client_name {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_name ;;
    description: "Generated full name"
  }

  dimension: client_profile_type {
    group_label: "Client"
    type: string
    sql: ${TABLE}.client_profile_type ;;
    description: "Client profile type"
  }

  dimension: client_user_id {
    group_label: "Client"
    type: number
    sql: ${TABLE}.client_user_id ;;
    description: "The id associated with one of the users' profiles which can only be associated
    with a single user_id. This id is only used in the back-end of the app"
  }

  dimension: company_name {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.company_name ;;
    description: "The name of the organization when registering on Deel platform"
  }

  dimension: company_segment {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce"
  }

  dimension: company_size_segment {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce"
  }

  dimension: worker_company_country {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_company_country ;;
    description: "Worker company country"
  }

  dimension: worker_country {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_country ;;
    description: "2 letter worker country code"
  }

  dimension: worker_country_id {
    group_label: "Worker"
    type: number
    sql: ${TABLE}.worker_country_id ;;
    description: "Numeric ID of the worker country"
  }

  dimension: worker_country_full_name {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_country_full_name ;;
    description: "Full name of the worker country"
  }

  dimension: worker_country_common_name {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_country_common_name ;;
    description: "Common name of the worker country"
  }

  dimension: worker_country_deel_region {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_country_deel_region ;;
    description: "Region the worker country is in, as defined by the RevOps team"
  }

  dimension: worker_country_sub_region {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_country_sub_region ;;
    description: "Sub-region the worker country is in, as defined by the RevOps team"
  }

  dimension: worker_country_official_name {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_country_official_name ;;
    description: "Official name of the worker country"
  }

  dimension_group: worker_created_at {
    group_label: "Worker"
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
    sql: ${TABLE}.worker_created_at ;;
    description: "When the worker profile was created"
  }

  dimension: worker_domain {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_domain ;;
    description: "the domain of the worker email"
  }

  dimension: worker_email {
    group_label: "Worker"
    type: string
    sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}.worker_email, 224)
          else ${TABLE}.worker_email
        end
     ;;
    description: "user email address (not being used anymore)"
  }

  dimension_group: worker_email_onboarded_at {
    group_label: "Worker"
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
    sql: ${TABLE}.worker_email_onboarded_at ;;
    description: "Date when an email started to use the platform or was deemed Onboarded"
  }

  dimension: worker_job_title {
    group_label: "Worker"
    type: string
    sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}.worker_job_title, 224)
          else ${TABLE}.worker_job_title
        end ;;
    description: "Worker job title"
  }

  dimension: worker_first_name {
    group_label: "Worker"
    type: string
    sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}.worker_first_name, 224)
          else ${TABLE}.worker_first_name
        end
     ;;
    description: "first name"
  }

  dimension: worker_last_name {
    group_label: "Worker"
    type: string
    sql:
        case
          when ${organization_id} = '3536' then sha2(${TABLE}.worker_last_name, 224)
          else ${TABLE}.worker_last_name
        end;;
    description: "last name/ surname / family name"
  }

  dimension: worker_kyc {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_kyc ;;
    description: "Worker Know Your Customer status"
  }

  dimension: worker_citizen_country {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_citizen_country ;;
    description: "Citizen country"
  }

  dimension: worker_residential_country {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_residential_country ;;
    description: "Residential country"
  }

  dimension: worker_tax_residence_country {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_tax_residence_country ;;
    description: "Tax residence country"
  }

  dimension_group: client_last_login_at {
    group_label: "Client"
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
    sql: ${TABLE}.client_last_login_at ;;
    description: "Client last login timestamp"
  }

  dimension_group: worker_last_login_at {
    group_label: "Worker"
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
    sql: ${TABLE}.worker_last_login_at ;;
    description: "Worker last login timestamp"
  }

  dimension: worker_legal_company_name {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_legal_company_name ;;
    description: "Worker legal company name"
  }


  dimension: worker_profile_type {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.worker_profile_type ;;
    description: "Type of the worker according to the contract type they have.
              contractor: profile_type = contractor and is_employee = false
              employee (eor):profile_type = contractor and is_employee = true
              hris_direct_employee: profile_type = hris_direct_employee
              direct_employee (gp): profile_type = direct_employee
              peo_employee: profile_type = peo_employee"
  }

  dimension: worker_user_id {
    group_label: "Worker"
    type: number
    sql: ${TABLE}.worker_user_id ;;
    description: "The id associated with one of the users' profiles which can only be associated
    with a single user_id. This id is only used in the back-end of the app"
  }

  dimension: cs_customer_tier {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.cs_customer_tier ;;
    description: "Tier value captured in the sfdc.CS_Customer_Tier__c field"
  }


  dimension_group: deel_hr_access_status_changed_at {
    group_label: "Organization"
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
    sql: ${TABLE}.deel_hr_access_status_changed_at ;;
    description: "When the organization most recently gained or lost access to HRIS features. Related to hrisEnabled field."
  }

  # Custom dimension requested by Gabriela Guidoli in DR-15196
  dimension: combined_contract_name_and_type {
    type: string
    group_label: "Contract Info"
    sql: iff(${contract_id} < 0, ${name}, ${contract_type});;
    description: "When the contract_id is negative —> it shows contract name, otherwise contract type."
  }

#  dimension: first_payment_date {
#    type: date
#    sql: ${TABLE}.org_first_payment_date ;;
#    description: "Date of the first paid invoice per organization (only consider type PAYMENT)          "
#  }

  dimension: industry {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.industry ;;
    description: "The industry the account's company is in"
  }

  dimension: is_contract_terminated {
    group_label: "Contract Terminations"
    type: yesno
    sql: ${TABLE}.has_termination_details ;;
    description: "Boolean showing whether the contract is terminated or not"
  }

  dimension: latest_cdd1_status {
    group_label: "cdd screenings"
    type: string
    sql: ${TABLE}.latest_cdd1_status ;;
    description: "Status of the last cdd1 screening"
  }

  dimension_group: latest_cdd1_created_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.latest_cdd1_created_at ;;
    description: "Timestamp of creation of the last cdd1 screening"
  }

  dimension_group: latest_cdd1_updated_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.latest_cdd1_updated_at ;;
    description: "Timestamp of update of the last cdd1 screening"
  }

  dimension: latest_cdd2_status {
    group_label: "cdd screenings"
    type: string
    sql: ${TABLE}.latest_cdd2_status ;;
    description: "Status of the last cdd2 screening"
  }

  dimension_group: latest_cdd2_created_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.latest_cdd2_created_at ;;
    description: "Timestamp of creation of the last cdd2 screening"
  }

  dimension_group: latest_cdd2_updated_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.latest_cdd2_updated_at ;;
    description: "Timestamp of update of the last cdd2 screening"
  }

  dimension: latest_hourly_report_type {
    group_label: "Payments / Salary"
    type: string
    sql: ${TABLE}.latest_hourly_report_type ;;
    description: "Type of the last line item"
  }

  dimension: latest_hourly_report_status {
    group_label: "Payments / Salary"
    type: string
    sql: ${TABLE}.latest_hourly_report_status ;;
    description: "Status of the last line item"
  }

  dimension_group: latest_hourly_report_reported_at {
    group_label: "Payments / Salary"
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
    sql: ${TABLE}.latest_hourly_report_reported_at ;;
    description: "When the last line item was reported"
  }

  dimension: legal_company_name_clean {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.legal_company_name_clean ;;
    description: "Clean legal name of an organization"
  }

  dimension: legal_entity_country_code {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.legal_entity_country_code ;;
    description: "Country code of the legal entity of the organization with the most active contracts"
  }

  dimension: org_country_id {
    group_label: "Organization"
    type: number
    sql: ${TABLE}.org_country_id ;;
    description: "Numeric ID of the org country"
  }

  dimension: organization_country {
    group_label: "Organization"
    type: number
    sql: ${TABLE}.organization_country_code ;;
    description: "2 letter org country code"
  }

  dimension: org_country_full_name {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.org_country_full_name ;;
    description: "Full name of the org country"
  }

  dimension: org_country_common_name {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.org_country_common_name ;;
    description: "Common name of the org country"
  }

  dimension: org_country_official_name {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.org_country_official_name ;;
    description: "Official name of the org country"
  }

  dimension: org_country_deel_region {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.org_country_deel_region ;;
    description: "Region the org country is in, as defined by the RevOps team"
  }

  dimension: org_country_sub_region {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.org_country_sub_region ;;
    description: "Sub-region the org country is in, as defined by the RevOps team"
  }

  dimension: termination_description {
    group_label: "Contract Terminations"
    type: string
    sql: ${TABLE}.termination_description ;;
    description: "Freetext description for termination"
  }

  dimension: termination_id {
    group_label: "Contract Terminations"
    type: number
    sql: ${TABLE}.termination_id ;;
    description: "Termination id"
  }

  dimension: termination_reason_id {
    group_label: "Contract Terminations"
    type: number
    sql: ${TABLE}.termination_reason_id ;;
    description: "Id of the termination reason. Doesn't exist for eor contracts."
  }

  dimension: termination_reason {
    group_label: "Contract Terminations"
    type: string
    sql: ${TABLE}.termination_reason ;;
    description: "name of termination reason"
  }

  dimension: termination_type {
    group_label: "Contract Terminations"
    type: string
    sql: ${TABLE}.termination_type ;;
    description: "Type of the termination"
  }

  dimension_group: termination_created_at {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.termination_created_at ;;
    description: "Timestamp for the termination creation"
  }

  dimension_group: termination_updated_at {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.termination_updated_at ;;
    description: "Timestamp for the termination update"
  }

  dimension: ic_termination_initiated_by_side {
    group_label: "Contract Terminations"
    type: string
    sql: ${TABLE}.ic_termination_initiated_by_side ;;
    description: "CONTRACTOR | CLIENT - side who initiate termination"
  }

  dimension_group: ic_termination_letter_created_at {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.ic_termination_letter_created_at ;;
    description: "timestamp for the creation of the termination letter"
  }

  dimension_group: ic_termination_letter_signed_at {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.ic_termination_letter_signed_at ;;
    description: "timestamp for both parties signing the termination letter"
  }

  dimension_group: ic_termination_letter_client_signed_at {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.ic_termination_letter_client_signed_at ;;
    description: "timestamp for the client signing the termination letter"
  }

  dimension_group: ic_termination_letter_worker_signed_at {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.ic_termination_letter_worker_signed_at ;;
    description: "timestamp for the worker signing the termination letter"
  }

  dimension_group: hris_termination_effective_from {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.termination_end_date ;;
    description: "termination date"
  }

  dimension_group: hris_termination_desired_end_date {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.termination_desired_end_date ;;
    description: "desired end date"
  }

  dimension_group: hris_termination_last_date_of_work {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.hris_termination_last_date_of_work ;;
    description: "date of the last work day"
  }

  dimension_group: hris_termination_client_confirmed_at {
    group_label: "Contract Terminations"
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
    sql: ${TABLE}.hris_termination_client_confirmed_at ;;
    description: "Datetime when client confirmed contract termination. Action = 'CLIENT_CONFIRMED'"
  }

  dimension: hris_termination_status {
    group_label: "Contract Terminations"
    type: string
    sql: ${TABLE}.hris_termination_status ;;
    description: "HRIS Termination Status"
  }

  dimension: contract_id_next {
    type: number
    group_label: "Contract movements"
    sql: ${TABLE}.contract_id_next ;;
    description: "Id of the next contract"
  }

  dimension: contract_type_group_next {
    type: string
    group_label: "Contract movements"
    sql: ${TABLE}.contract_type_group_next ;;
    description: "Contract type group of the next contract"
  }

  dimension: contract_type_main_next {
    type: string
    group_label: "Contract movements"
    sql: ${TABLE}.contract_type_main_next ;;
    description: "Contract type main of the next contract"
  }

  dimension: avg_monthly_revenue_next {
    type: string
    group_label: "Contract movements"
    sql: ${TABLE}.avg_monthly_revenue_next ;;
    description: "Avg monthly revenue generated by the next contract"
  }

  dimension: total_revenue_diff {
    type: string
    group_label: "Contract movements"
    sql: ${TABLE}.total_revenue_diff ;;
    description: "Difference between total revenue generated between the previous and next contract"
  }

  dimension: days_to_reactivate {
    type: number
    group_label: "Contract movements"
    sql: ${TABLE}.days_to_reactivate ;;
    description: "Days between the deactivation of the previous contract and activation of the contract"
  }

  dimension: reactivation_is_within_abs90_days {
    type: yesno
    group_label: "Contract movements"
    sql: ${TABLE}.reactivation_is_within_abs90_days ;;
    description: "Boolean showing if days between prev contract deactivation and next contract activation is within -90 and 90 days."
  }

  dimension: is_activated_before_reactivation {
    type: yesno
    group_label: "Contract movements"
    sql: ${TABLE}.is_activated_before_reactivation ;;
    description: "Boolean showing whether the next contract is activated before the deactivation of the previous contract."
  }

  dimension_group: activated_next {
    group_label: "Contract movements"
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
    sql: CAST(${TABLE}."ACTIVATED_AT_NEXT" AS TIMESTAMP_NTZ) ;;
    description: "Timestamp where the next contract becomes active (activation logic is different for each contract type)"
  }

  dimension_group: deactivated_next {
    group_label: "Contract movements"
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
    sql: CAST(${TABLE}."DEACTIVATED_AT_NEXT" AS TIMESTAMP_NTZ) ;;
    description: "Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)"
  }

  dimension: avg_monthly_revenue {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.avg_monthly_revenue ;;
    description: "Avg monthly revenue generated by the contract"
  }

  dimension: avg_monthly_saas_revenue_last_6_months {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.avg_monthly_saas_revenue_last_6_months ;;
    description: "Avg monthly SaaS revenue generated by the contract in the last 6 closed months"
  }

  dimension: total_revenue {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.total_revenue ;;
    description: "Total revenue generated by the contract"
  }

  dimension: unique_months_generating_revenue {
    type: number
    group_label: "Revenue"
    sql: ${TABLE}.unique_months_generating_revenue ;;
    description: "Distinct number of months where there is a revenue figure against the contract"
  }

  dimension: eor_employee_contract_id {
    type: number
    sql: ${TABLE}.eor_employee_contract_id ;;
    description: "Contract ID of EOR Employee contract. Can be joined to public.contract where contract_type = 'employee'"
  }

  dimension: eor_employee_contract_oid {
    type: string
    sql: ${TABLE}.eor_employee_contract_oid ;;
    description: "Contract OID of EOR Employee contract."
  }

  dimension: eor_employee_contract_admin_dash_link {
    type: string
    sql: ${TABLE}.eor_employee_contract_admin_dash_link ;;
    description: "Link to admin platform for EOR Employee contract."
  }

  dimension: eor_signature_on_sow {
    type: string
    sql: ${TABLE}.eor_signature_on_sow ;;
    description: "Signature of EOR (usually Deel) on Statement of Work (SOW)"
  }

  dimension: eor_signature_on_ea {
    type: string
    sql: ${TABLE}.eor_signature_on_ea ;;
    description: "Signature of EOR (usually Deel) on Employment Agreement (EA)"
  }

  dimension_group: eor_signed_sow_at {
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
    sql: ${TABLE}.eor_signed_sow_at ;;
    description: "Timestamp when EOR (usually Deel) signed Statement of Work (SOW)"
  }

  dimension: is_abandoned_ic_contract {
    type: yesno
    group_label: "Contract Info"
    sql: ${TABLE}.is_abandoned_ic_contract ;;
    description: "Returns true if it has been more than 4 months since last invoice submission for that ic contract."
  }

  dimension: time_from_client_entity_to_contract_creation_days {
    type: number
    group_label: "Contract Info"
    description: "Days between the creation of the client's legal entity and the creation of the contract."
    sql: ${TABLE}."TIME_FROM_CLIENT_ENTITY_TO_CONTRACT_CREATION_DAYS" ;;
  }

  dimension: account_owner_manager_id {
    type: string
    sql: ${TABLE}.account_owner_manager_id ;;
    description: "ID of the user's manager"
  }

  dimension: account_owner_id {
    group_label: "Salesforce"
    type: number
    hidden: yes
    sql: ${TABLE}."ACCOUNT_OWNER_ID" ;;
    description: "User ID of the account owner, mapping to Salesforce Users"
  }

  dimension: account_owner_name {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.account_owner_name ;;
    description: "The user's name"
  }

  dimension: is_account_owner_active {
    group_label: "Salesforce"
    type: yesno
    sql: ${TABLE}.is_account_owner_active ;;
    description: "True if the user is currently employed at Deel (for analysis of old cohorts we include past employees as well in our datasets)"
  }

  dimension: account_owner_products {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.account_owner_products ;;
    description: "List of Products the user is supporting"
  }

  dimension: cdd1_date_of_screening {
    group_label: "cdd screenings"
    type: date
    sql: ${TABLE}.cdd1_date_of_screening ;;
    description: "Date of the screening if organization has at least 1 screening"
  }

  dimension_group: cdd1_created_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.cdd1_created_at ;;
    description: "Timestamp of creation of the cdd1 screening"
  }

  dimension_group: cdd1_updated_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.cdd1_updated_at ;;
    description: "Timestamp of update of the cdd1 screening"
  }

  dimension_group: eor_signed_ea_at {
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
    sql: ${TABLE}.eor_signed_ea_at ;;
    description: "Timestamp when EOR (usually Deel) signed Employment Agreement (EA)"
  }

  dimension: time_to_countersign_eor_ea {
    type: number
    sql: ${TABLE}.time_to_countersign_eor_ea ;;
    description: "Time for EOR (usually Deel) to countersign Employment Agreement (EA)"
  }

  dimension: msa_unique_key {
    type: string
    sql: ${TABLE}.msa_unique_key ;;
    description: "Unique key consisting of the Contract ID and its corresponding MSA (Master Service Agreement)"
  }

  dimension: msa_contract_id {
    type: number
    sql: ${TABLE}.msa_contract_id ;;
    description: "ID of the MSA contract. Can be joined to stg_deel_public__contract. Not available for EOR MSA's."
  }

  dimension: msa_document_id {
    type: string
    sql: ${TABLE}.msa_document_id ;;
    description: "Document ID of the MSA contract. Can be joined to stg_deel_public__supporting_legal_documents. Only available for IC (Shield) and EOR MSA's."
  }

  dimension: msa_type {
    type: string
    sql: ${TABLE}.msa_type ;;
    description: "Type of MSA (shield_msa, eor_msa, gp_client_agreement, or peo_csa)"
  }

  dimension: msa_admin_dash_link {
    type: string
    sql: ${TABLE}.msa_admin_dash_link ;;
    description: "URL of MSA contract on Admin."
  }

  dimension_group: msa_effective_date {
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
    sql: ${TABLE}.msa_effective_date ;;
    description: "Timestamp when the latest MSA is effective from."
  }

  dimension_group: msa_deel_signed_at {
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
    sql: ${TABLE}.msa_deel_signed_at ;;
    description: "Timestamp when MSA was signed by Deel."
  }

  dimension_group: msa_client_signed_at {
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
    sql: ${TABLE}.msa_client_signed_at ;;
    description: "Timestamp when the MSA was signed by client."
  }

  dimension_group: msa_created_at {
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
    sql: ${TABLE}.msa_created_at ;;
    description: "Timestamp when MSA was created"
  }

  dimension_group: msa_updated_at {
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
    sql: ${TABLE}.msa_updated_at ;;
    description: "Timestamp when MSA was last updated"
  }

  dimension: cdd1_status {
    group_label: "cdd screenings"
    type: string
    sql: ${TABLE}.cdd1_status ;;
    description: "Status of the last cdd1 screening"
  }

  dimension: cdd2_status {
    group_label: "cdd screenings"
    type: string
    sql: ${TABLE}.cdd2_status ;;
    description: "Status of the cdd2 screening"
  }

  dimension_group: cdd2_created_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.cdd2_created_at ;;
    description: "Timestamp of creation of the  cdd2 screening"
  }

  dimension_group: cdd2_updated_at {
    group_label: "cdd screenings"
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
    sql: ${TABLE}.cdd2_updated_at ;;
    description: "Timestamp of update of the cdd2 screening"
  }

  dimension: csm_name {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "CSM name."
  }

  dimension: csm_email {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.csm_email ;;
    description: "CSM email pulled from the SF_CSM_EMAIL in Salesforce"
  }

  dimension: csm_manager_name {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.csm_manager_name ;;
    description: "Csm's manager name"
  }

  dimension: csm_segment {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.csm_segment ;;
    description: "Csm segment"
  }

  dimension: csm_title {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.csm_title ;;
    description: "Csm title"
  }

  dimension: csm_sub_department {
    group_label: "Salesforce"
    type: string
    sql: ${TABLE}.csm_sub_department ;;
    description: "Csm sub department"
  }

    ################
    # SETS
    ################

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
        effective_date_time,
        client_signed_time,
        contractor_signed_time,
        completed_at_time,
      ]
    }


    set: details {
      fields: [
        contract_id,
        client_profile_id,
        client.name,
        organization.company_name,
        time_to_countersign,
        contract_type_group,
        status
      ]
    }


    #####################
    # CUSTOM DIMENSIONS
    #####################

    dimension: admin_web_link {
      type: string
      sql: concat(${TABLE}."ADMIN_DASH_LINK", '/details');;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
    }

    dimension: admin_payslip_link {
      type: string
      sql: concat(${TABLE}."ADMIN_DASH_LINK", '/payslips');;
      link: {
        label: "Go to admin dashboard"
        url: "{{ value }}"
      }
    }

    dimension_group: contractor_signed_timezone {
      type: time
      timeframes: [
        date,
        time,
      ]
      sql: convert_timezone(${timezone}, ${TABLE}."WORKER_SIGNED_AT") ;;
    }

    dimension_group: client_signed_timezone {
      group_label: "Contract Info"
      type: time
      timeframes: [
        date,
        time,
      ]
      sql: convert_timezone(${timezone}, ${TABLE}."CLIENT_SIGNED_AT") ;;
    }

    dimension: status_order {
      type: number
      sql: CASE
            WHEN ${status} = 'new' THEN 0
            WHEN ${status} = 'under_review' THEN 1
            WHEN ${status} = 'rejected' THEN 2
            WHEN ${status} = 'waiting_for_employee_contract' THEN 3
            WHEN ${status} = 'waiting_for_eor_sign' THEN 4
            WHEN ${status} = 'waiting_for_employee_sign' THEN 6
            WHEN ${status} = 'waiting_for_contractor_sign' THEN 7
            WHEN ${status} = 'awaiting_deposit_payment' THEN 8
            WHEN ${status} = 'waiting_for_client_payment' THEN 9
            WHEN ${status} = 'processing_payment' THEN 10
            WHEN ${status} = 'in_progress' THEN 11
            WHEN ${status} = 'completed' THEN 12
            WHEN ${status} = 'cancelled' THEN 13
            WHEN ${status} = 'user_cancelled' THEN 14
            ELSE 15
          END;;
    }

    dimension: payment_cycle_status_is_overdue_or_on_time {
      type: string
      sql:  case when ${payment_cycle_status} in ('overdue') then 'Overdue'
          else 'On_Time'
    end   ;;
      description: "Groups to Indicates if payment was made on time or overdue"
    }

    dimension: days_since_last_update {
      type: number
      label: "Days since last contract update"
      value_format: "0.00"
      sql: datediff('hour', ${updated_at_raw}, current_timestamp()) / 24 ;;
    }

    dimension: hours_since_last_status_updated {
      type: number
      sql: datediff(hours, ${last_status_updated_time}, current_timestamp()) ;;
      description: "Time in hours since the last contract status update."
    }

    dimension: days_since_last_status_updated {
      type: number
      sql: datediff(hours, ${last_status_updated_time}, current_timestamp()) / 24 ;;
      description: "Time in hours since the last contract status update."
    }

    dimension: days_since_last_update_sla_status {
      type: string
      label: "SLA status based on days since last update"
      sql: case
          when ${days_since_last_status_updated} < 1.0 then 'A) Within SLA'
          when ${days_since_last_status_updated} < 2.0 then 'B) SLA in risk'
          when ${days_since_last_status_updated} >= 2.0 then 'C) SLA missed'
         end ;;
      html: {% if value == 'A) Within SLA' %}
            <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
            {% elsif value == 'B) SLA in risk' %}
            <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
            {% elsif value == 'C) SLA missed' %}
            <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
            {% else %}
            <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
            {% endif %}
            ;;
    }

    dimension: days_since_last_update_sla_status_country_specific {
      type: string
      label: "SLA status based on days since last update"
      sql: case
          when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} <= 0 then 'C) SLA missed'
          when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} <= 1 then 'B) SLA in risk'
          when coalesce(${eor_start_date_buffer},2) - ${days_since_last_status_updated} >= 1 then 'A) Within SLA'
         end ;;
      html: {% if value == 'A) Within SLA' %}
          <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == 'B) SLA in risk' %}
          <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% elsif value == 'C) SLA missed' %}
          <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
          <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %}
          ;;
      description: "SLA category based on eor country data - valid only for contracts awaiting EOR to send EA."
    }

    dimension: days_to_miss_country_specific_SLA {
      type: number
      sql: ${eor_start_date_buffer} - ${days_since_last_status_updated} ;;
      description: "Days left to miss SLA for sending EA."
    }

    parameter: timeframe_picker {
      label: "Date Aggregation"
      type: string
      allowed_value: { value: "Date" }
      allowed_value: { value: "Week" }
      allowed_value: { value: "Month" }
      allowed_value: { value: "Quarter" }
      default_value: "Date"
    }

    dimension: dynamic_timeframe_contractor_signed {
      type: string
      sql:
          CASE
          WHEN {% parameter timeframe_picker %} = 'Date' THEN ${contractor_signed_date}
          WHEN {% parameter timeframe_picker %} = 'Week' THEN ${contractor_signed_week}
          WHEN {% parameter timeframe_picker %} = 'Month' THEN ${contractor_signed_month}
          WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${contractor_signed_quarter}
          END ;;
    }

    dimension: ic_paid_work_last_complete_month {
      group_label: "IC Earnings"
      label: "IC Paid Submitted Work Last Complete Month (USD)"
      description: "Total amount paid to the contractor for the submitted work in the last complete month (USD)"
      type: number
      value_format: "0.00"
      sql: ${TABLE}."PAID_WORK_LAST_COMPLETE_MONTH_AMOUNT_USD" ;;
    }

    dimension: annualized_ic_earnings {
      group_label: "IC Earnings"
      label: "Annualized IC Earnings (USD)"
      description: "Annualized contractor's earnings based on the amount paid to the contractor for the submitted work in the last complete month (USD)"
      type: number
      value_format: "0.00"
      sql: ${ic_paid_work_last_complete_month} * 12 ;;
    }

    # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs before the contractor
    dimension: time_contract_create_to_client_signed {
      label: "# Hours Contract Create To Client Signed"
      description: "Number of hours between the moment the contract is created and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${created_at_raw}, ${client_signed_raw}) ;;
    }

    # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is the same person as the person creating the contract and (iii) the client signs after the contractor
    dimension: time_contractor_signed_to_client_signed {
      label: "# Hours Contractor Signed To Client Signed"
      description: "Number of hours between the moment the contractor signs and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${contractor_signed_raw}, ${client_signed_raw}) ;;
    }

    # to calculate client signing time when the contractor creates the contract
    dimension: time_invited_client_at_to_client_signed {
      label: "# Hours Invited Client At To Client Signed"
      description: "Number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${ic_client_invited_at_raw}, ${client_signed_raw}) ;;
    }

    # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs before the client
    dimension: time_contract_create_to_contractor_signed {
      label: "# Hours Contract Create To Contractor Signed"
      description: "Number of hours between the moment the contract is created and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${created_at_raw}, ${contractor_signed_raw}) ;;
    }

    # to calculate contractor signing time when (i) the contractor creates the contract and (ii) the contractor signs after the client
    dimension: time_client_signed_to_contractor_signed {
      label: "# Hours Client Signed To Contractor Signed"
      description: "Number of hours between the moment the client signs and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${client_signed_raw}, ${contractor_signed_raw}) ;;
    }

    # to calculate contractor signing time when the client creates the contract
    dimension: time_invited_contractor_at_to_contractor_signed {
      label: "# Hours Invited Contractor At To Contractor Signed"
      description: "Number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
      type: number
      value_format: "0.00"
      sql: datediff('hour', ${ic_contractor_invited_at_raw}, ${contractor_signed_raw}) ;;
    }


    # FIELDS FOR I9 US VERIFICATION

    dimension: i9_sections_1_status {
      type: string
      label: "I9 section 1 status"
      sql: ${TABLE}."I9_SECTIONS_1_STATUS" ;;
      html:
          {% if value == 'approved' %}
            <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
            <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %} ;;
    }

    dimension: i9_sections_2_status {
      type: string
      label: "I9 section 2 status"
      sql: ${TABLE}."I9_SECTIONS_2_STATUS" ;;
      html:
          {% if value == 'approved' %}
            <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
            <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %} ;;
    }

    dimension: is_new_i9_process {
      group_label: "I9 dimensions - US only"
      type: yesno
      sql: case
          when ${contract_type} = 'eor' and ${eor_signed_ea_at_date} >= '2023-08-01'::date then true
          when ${contract_type} = 'global_payroll' and ${start_date} >= '2023-08-16'::date then true
          else false
         end
          ;;
    }

    dimension: is_i9_section_2_approved {
      group_label: "I9 dimensions - US only"
      type: yesno
      sql: iff(${i9_sections_2_status} = 'approved', true, false) ;;
    }

    dimension: i9_deadline {
      group_label: "I9 dimensions - US only"
      type: date
      sql: case
            when ${country} = 'US' and ${is_new_i9_process} = 'no' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then '2023-08-31'::date
            when ${contract_type} = 'eor' and ${country} = 'US' and ${is_new_i9_process} = 'yes' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then dateadd('day', 3, ${eor_signed_ea_at_date}::date)
            when ${contract_type} = 'global_payroll' and ${country} = 'US' and ${is_new_i9_process} = 'yes' and (${i9_sections_2_status} != 'approved' or ${i9_sections_2_status} is null) then dateadd('day', 3, ${start_date}::date)
         end;;
    }

    dimension: i9_days_left_before_deadline {
      group_label: "I9 dimensions - US only"
      type: number
      value_format_name: decimal_1
      sql: iff(${country}= 'US', datediff('hour', current_timestamp(), ${i9_deadline}) / 24, null) ;;
    }

    dimension: i9_deadline_missed {
      group_label: "I9 dimensions - US only"
      type: yesno
      sql: iff(${i9_days_left_before_deadline} < 0, true, false) ;;
      html:
          {% if value == 'Yes' %}
            <div style="color: black; background-color: #e38b78; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% else %}
            <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
          {% endif %} ;;
    }


    ###############
    # MEASURES
    ###############

    measure: count {
      type: count
      group_label: "Contract Info measures"
      drill_fields: [detail*]
    }

    measure: count_contracts_w_visa {
      type: sum
      group_label: "Global mobility measures"
      sql: case when ${has_work_visa} = 'true' then 1 else 0 end ;;
      drill_fields: [details*]
    }

    measure: count_salary_match {
      type: sum
      group_label: "Salary insight measures"
      sql: case when ${is_salary_insight_match} = 'true' then 1 else 0 end ;;
      drill_fields: [details*]
    }

    measure: avg_time_countersign {
      group_label: "Contract Info measures"
      type:  average
      precision: 2
      value_format: "0.00"
      sql: ${time_to_countersign} ;;
      drill_fields: [details*]
    }

    measure: median_time_countersign {
      group_label: "Contract Info measures"
      type:  number
      value_format: "0.00"
      sql: median(${time_to_countersign}) ;;
      drill_fields: [details*]
    }

    measure: avg_days_since_last_update {
      group_label: "Contract Info measures"
      type: average
      label: "Avg days since last contract update"
      value_format: "0.00"
      sql: ${days_since_last_update} ;;
      drill_fields: [detail*]
    }

    measure: avg_days_since_last_status_updated {
      group_label: "Contract Info measures"
      type: average
      label: "Avg days since last status updated"
      value_format: "0.00"
      sql: ${days_since_last_status_updated} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_contract_create_to_client_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Contract Create To Client Signed"
      description: "Avg number of hours between the moment the contract is created and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_contract_create_to_client_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Contract Create To Client Signed"
      description: "Median number of hours between the moment the contract is created and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_contractor_signed_to_client_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Contractor Signed To Client Signed"
      description: "Avg number of hours between the moment the contractor signs and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contractor_signed_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_invited_client_at_to_client_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Invited Client At To Client Signed"
      description: "Median number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
      value_format: "0.00"
      sql: ${time_invited_client_at_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_invited_client_at_to_client_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Invited Client At To Client Signed"
      description: "Average number of hours between the moment the client is invited to sign the contract (by the contractor) and the moment the client signs"
      value_format: "0.00"
      sql: ${time_invited_client_at_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_contractor_signed_to_client_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Contractor Signed To Client Signed"
      description: "Median number of hours between the moment the contractor signs and the moment the client signs"
      value_format: "0.00"
      sql: ${time_contractor_signed_to_client_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_contract_create_to_contractor_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Contract Create To Contractor Signed"
      description: "Avg number of hours between the moment the contract is created and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_contract_create_to_contractor_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Contract Create To Contractor Signed"
      description: "Median number of hours between the moment the contract is created and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_contract_create_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: avg_time_client_signed_to_contractor_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Client Signed To Contractor Signed"
      description: "Avg number of hours between the moment the client signs and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_client_signed_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_client_signed_to_contractor_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Client Signed To Contractor Signed"
      description: "Median number of hours between the moment the client signs and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_client_signed_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: average_time_invited_contractor_at_to_contractor_signed {
      group_label: "Contract Info measures"
      type: average
      label: "Avg # Hours Invited Contractor At To Contractor Signed"
      description: "Average number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_invited_contractor_at_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

    measure: median_time_invited_contractor_at_to_contractor_signed {
      group_label: "Contract Info measures"
      type: median
      label: "Median # Hours Invited Contractor At To Contractor Signed"
      description: "Median number of hours between the moment the contractor is invited to sign the contract (by the client) and the moment the contractor signs"
      value_format: "0.00"
      sql: ${time_invited_contractor_at_to_contractor_signed} ;;
      drill_fields: [detail*]
    }

  measure: realized_avg_mrr_last_6_months {
    group_label: "Contract Info measures"
    type: sum
    label: "Total Realized Avg MRR in Last 6 Months"
    description: "Sum of Avg realized SaaS revenue of past 6 closed months per contract"
    value_format_name: usd_0
    sql: ${avg_monthly_saas_revenue_last_6_months} ;;
    drill_fields: [detail*]
  }

    # measure: count_eligible_workers_for_advance {
    #   group_label: "Worker Info measures"
    #   type: count_distinct
    #   sql: ${worker_profile_id} ;;
    #   drill_fields: [detail*]
    #   filters: [is_eligible_for_advance: "yes"]
    #   description: "The number of workers eligible for deel advance"
    # }


    measure: count_i9_section_2_approved {
      type: count
      group_label: "I9 measures - US only"
      filters: [is_i9_section_2_approved: "Yes"]
    }

    measure: count_i9_section_2_not_approved {
      type: count
      group_label: "I9 measures - US only"
      filters: [is_i9_section_2_approved: "No", contract_type: "employee, global_payroll"]
    }

    measure: count_i9_section_2_not_approved_deadline_missed {
      type: count
      group_label: "I9 measures - US only"
      filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "Yes"]
    }

    measure: count_i9_section_2_not_approved_deadline_in_3_days {
      type: count
      group_label: "I9 measures - US only"
      filters: [is_i9_section_2_approved: "No", i9_deadline_missed: "No", i9_days_left_before_deadline: "<=3"]
    }
  }

view: dim_legal_entity {
  sql_table_name:
    -- if dev -- dev_analytics.core.dim_legal_entity
    -- if prod -- analytics.core.dim_legal_entity
    ;;


  dimension: legal_entity_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: legal_entity_uuid {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_UUID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: legal_type {
    type: string
    sql: ${TABLE}."LEGAL_TYPE" ;;
  }

  dimension: entity_type {
    description: "The type of entity. String value pulled directly from the entity source"
    type: string
    sql: ${TABLE}."ENTITY_TYPE" ;;
  }

  dimension: registration_number {
    type: string
    sql: ${TABLE}."REGISTRATION_NUMBER" ;;
  }

  dimension: vat_id {
    type: string
    sql: ${TABLE}."VAT_ID" ;;
  }

  dimension: insurance_buyer_id {
    label: "Insurance Buyer ID"
    description: "This is the number we will use to identify the client for insurance purposes"
    type: string
    sql: ${TABLE}."INSURANCE_BUYER_ID" ;;
  }

  dimension: alviere_status {
    type: string
    sql: ${TABLE}."ALVIERE_STATUS" ;;
  }

  dimension: alviere_approval_duration_mins {
    type: number
    sql: ${TABLE}.alviere_approval_duration_mins;;
    description: "minutes it takes to complete Alviere screening"
  }

  dimension: alviere_status_reason {
    type: string
    sql: ${TABLE}."ALVIERE_STATUS_REASON" ;;
  }

  dimension: is_entity_management_enabled {
    type: yesno
    sql: ${TABLE}.is_entity_management_enabled ;;
    description: "Boolean for the entity having entity management product activated"
  }

  dimension_group: entity_management_enabled_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.entity_management_enabled_at ;;
    description: "timestamp for entity management product activation"
  }

  dimension_group: alviere_start_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.alviere_start_at ;;
  }

  dimension_group: alviere_updated_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.alviere_updated_at ;;
  }

  dimension: is_deel_shield {
    type: yesno
    sql: ${TABLE}."IS_DEEL_SHIELD" ;;
  }

  dimension: is_gp_expenses_enabled {
    type: yesno
    sql: ${TABLE}."IS_GP_EXPENSES_ENABLED" ;;
  }

  dimension: is_gp_plugin_enabled {
    type: yesno
    sql: ${TABLE}."IS_GP_PLUGIN_ENABLED" ;;
    description: "True if legal entity enabled GP plugin integration."
  }

  dimension: is_missing_information {
    type: yesno
    sql: ${TABLE}."IS_MISSING_INFORMATION" ;;
    description: "True if legal entity has 'missing info' as indicated in admin.

    This check consists of: legal entity vat_id, legal entity registration number,
    or organization industry being null or not.

    Note, this is not a completely accurate check, since the 'missing info' label in admin
    requires from frontend logic we are not able to reproduce.

    Namely, there is a check for valid legal entity registration number in the frontend. Here,
    we simply just check if the registration number is null or not."
  }

  dimension: is_expense_card_enabled {
    type: yesno
    description: "this boolean indicates if an expense card is enabled for that legal entity"
    sql: ${TABLE}.is_expense_card_enabled ;;
  }

  dimension: has_org_opted_in_ghq_for_peo {
    type: yesno
    description: "Whether or not the org requires a General Health Questionnaire. This happens when they select Benefits Admin under Services"
    sql: ${TABLE}."HAS_ORG_OPTED_IN_GHQ_FOR_PEO" ;;
  }

  dimension: country_code {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: province {
    type: string
    sql: ${TABLE}."PROVINCE" ;;
  }

  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
    description: "payment method of the entity, e.g, DEEL vs SELF"
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  dimension: street {
    type: string
    sql: ${TABLE}."STREET" ;;
  }

  dimension: ZIP {
    type: string
    sql: ${TABLE}."ZIP" ;;
  }

  dimension: postal_address_country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}.postal_address_country ;;
    description: "Legal entity postal country from postaladdress JSON"
  }

  dimension: postal_address_province {
    type: string
    sql: ${TABLE}.postal_address_province ;;
    description: "Legal entity postal state from postaladdress JSON"
  }

  dimension: postal_address_city {
    type: string
    sql: ${TABLE}.postal_address_city ;;
    description: "Legal entity postal city from postaladdress JSON"
  }

  dimension: postal_address_street {
    type: string
    sql: ${TABLE}.postal_address_street ;;
    description: "Legal entity postal street from postaladdress JSON"
  }

  dimension: postal_address_zip {
    type: string
    sql: ${TABLE}.postal_address_zip ;;
    description: "Legal entity postal ZIP code from postaladdress JSON"
  }

  dimension: credit_score {
    label: "Credit Score"
    description: "The current client score"
    type: string
    sql: ${TABLE}."CREDIT_SCORE" ;;
  }

  dimension: credit_limit_currency {
    label: "Currency of Credit Limit"
    description: "The credit limit currency"
    type: string
    sql: ${TABLE}."CREDIT_LIMIT_CURRENCY" ;;
  }

  dimension: credit_limit {
    label: "Credit Limit"
    description: "The limit of credit they can get from Deel"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."CREDIT_LIMIT" ;;
  }

  dimension: insurance_amount {
    label: "Insurance Amount"
    description: "Amount covered by insurance"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."INSURANCE_AMOUNT" ;;
  }

  dimension: registration_status {
    label: "Registration Status"
    description: "Status of registration can be READY, DRAFT or PROCESSING"
    type: string
    sql: ${TABLE}."REGISTRATION_STATUS" ;;
  }

  dimension: sic_number {
    description: "4-digit number representing a specific industry or activity."
    type: string
    sql: ${TABLE}.sic_number ;;
  }

  dimension: industry {
    description: "Description of the industry or economic activity."
    type: string
    sql: ${TABLE}.industry ;;
  }

  dimension: user_provided_industry {
    description: "User-provided industry name if not in the default list."
    type: string
    sql: ${TABLE}.user_provided_industry ;;
  }

  dimension: industry_category {
    description: "Category of the industry selection. 'industry not listed' means the industry was not found in the predefined list."
    type: string
    sql: ${TABLE}.industry_category ;;
  }

  dimension: division {
    description: "High-level classification of industries by economic sector."
    type: string
    sql: ${TABLE}.division ;;
  }

  dimension: handover_status {
    label: "Handover Status"
    description: "The status of when we execute audit for GP implementation"
    type: string
    sql: ${TABLE}.handover_status ;;
  }

  dimension: is_active {
    type: yesno
    description: "Boolean field indicating if an entity is active"
    sql:
    ${TABLE}."REGISTRATION_STATUS" = 'READY'
    AND ${TABLE}."ARCHIVED_AT" IS NULL ;;
  }

  dimension: product_codes {
    label: "Chosen Products"
    group_label: "Onboarding Chosen Products"
    description: "Array with all the chosen products while creating the entity"
    type: string
    sql: ${TABLE}.product_codes ;;
  }

  dimension: has_cor {
    type: yesno
    sql: ${TABLE}.has_cor ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen Contractor of Record Product while Onboarding"
  }

  dimension: has_mob {
    type: yesno
    sql: ${TABLE}.has_mob ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen Immigration Product while Onboarding"
  }

  dimension: has_eor {
    type: yesno
    sql: ${TABLE}.has_eor ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen EOR Product while Onboarding"
  }

  dimension: has_ic {
    type: yesno
    sql: ${TABLE}.has_ic ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen IC Product while Onboarding"
  }

  dimension: has_eng {
    type: yesno
    sql: ${TABLE}.has_eng ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen Engage Product while Onboarding"
  }

  dimension: has_peo {
    type: yesno
    sql: ${TABLE}.has_peo ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen PEO Product while Onboarding"
  }

  dimension: has_other {
    type: yesno
    sql: ${TABLE}.has_other ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen Other Product while Onboarding"
  }

  dimension: has_gp {
    type: yesno
    sql: ${TABLE}.has_gp ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen GP Product while Onboarding"
  }

  dimension: has_it {
    type: yesno
    sql: ${TABLE}.has_it ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen Deel IT Product while Onboarding"
  }

  dimension: has_usp {
    type: yesno
    sql: ${TABLE}.has_usp ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen USP Product while Onboarding"
  }

  dimension: has_dhr {
    type: yesno
    sql: ${TABLE}.has_dhr ;;
    group_label: "Onboarding Chosen Products"
    description: "Boolean for chosen Deel HR Product while Onboarding"
  }

  dimension_group: archived_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."ARCHIVED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Timestamp when entity was archived, indicating no longer active."
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: gp_plugin_enabled_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."GP_PLUGIN_ENABLED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Time when legal entity enabled GP plugin integration."
  }

  dimension_group: deleted_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: services_selected_at {
    type: time
    description: "Timestamp when services were selected"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SERVICES_SELECTED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ghq_started_at {
    type: time
    description: "Timestamp when GHQ (Group Health Questionnaire) was started"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."GHQ_STARTED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ghq_submitted_at {
    type: time
    description: "Timestamp when GHQ (Group Health Questionnaire) was submitted"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."GHQ_SUBMITTED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ru_started_at {
    type: time
    description: "Timestamp when RU (Risk Underwriting Questionnaire) was started"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."RU_STARTED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ru_submitted_at {
    type: time
    description: "Timestamp when RU (Risk Underwriting Questionnaire) was submitted"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."RU_SUBMITTED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: client_added_to_peo_prospect_tracker_at {
    type: time
    description: "Timestamp when client was added to PEO Prospect tracker"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CLIENT_ADDED_TO_PEO_PROSPECT_TRACKER_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: credit_score_created {
    type: time
    description: "Time when the legal entity credit score record was added"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREDIT_SCORE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: credit_score_updated {
    type: time
    description: "Last time when the legal entity credit score record was updated"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREDIT_SCORE_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_gp_cycle_start_date {
    label: "First GP cycle start"
    type: time
    description: "First Global Payroll cycle start date regardless of the type of payroll (regular, off cycle, etc...)"
    timeframes: [date, month, year]
    sql: ${TABLE}.first_gp_cycle_start_date ;;
  }

  dimension_group: first_gp_regular_cycle_start_date {
    label: "First GP Regular cycle start"
    type: time
    description: "First Global Payroll regular cycle start date"
    timeframes: [date, month, year]
    sql: ${TABLE}.first_gp_regular_cycle_start_date ;;
  }

  dimension_group: first_eor_cycle_start_date {
    label: "First EOR cycle start"
    type: time
    description: "First EOR cycle start date regardless of the type of payroll (regular, off cycle, etc...)"
    timeframes: [date, month, year]
    sql: ${TABLE}.first_eor_cycle_start_date ;;
  }

  dimension_group: first_eor_regular_cycle_start_date {
    label: "First EOR Regular cycle start"
    type: time
    description: "First EOR regular cycle start date"
    timeframes: [date, month, year]
    sql: ${TABLE}.first_eor_regular_cycle_start_date ;;
  }

  dimension_group: first_peo_cycle_start_date {
    label: "First PEO cycle start"
    type: time
    description: "First PEO cycle start date regardless of the type of payroll (regular, off cycle, etc...)"
    timeframes: [date, month, year]
    sql: ${TABLE}.first_peo_cycle_start_date ;;
  }

  dimension_group: first_peo_regular_cycle_start_date {
    label: "First PEO Regular cycle start"
    type: time
    description: "First PEO regular cycle start date"
    timeframes: [date, month, year]
    sql: ${TABLE}.first_peo_regular_cycle_start_date ;;
  }

  dimension: sequence_number_of_entity_per_org {
    type: number
    sql: ${TABLE}."SEQUENCE_NUMBER_OF_ENTITY_PER_ORG" ;;
  }

  dimension: payroll_type {
    type: string
    sql: ${TABLE}.payroll_type ;;
    description: "The payroll type based on the payroll settings for entities. Values can be PAYROLL_CONNECT, US_PAYROLL, GP, EOR, PEO and NOT_AVAILABLE for entities without payroll settings created"
  }

  dimension: is_sgp_entity {
    type: yesno
    group_label: "SGP and PAYGROUP Flags"
    description: "TRUE indicates it is an entity migrated from Safeguard (SGP) system "
    sql: ${TABLE}.is_sgp_entity ;;
  }

  dimension: is_paygroup_entity {
    type: yesno
    group_label: "SGP and PAYGROUP Flags"
    description: "TRUE indicates it is an entity migrated from Paygroup system"
    sql: ${TABLE}.is_paygroup_entity ;;
  }

  dimension: is_sgp_360 {
    type: yesno
    group_label: "SGP and PAYGROUP Flags"
    description: "TRUE indicates it is an entity migrated from Safeguard (SGP) system, entity type SGP 360"
    sql: ${TABLE}.is_sgp_360 ;;
  }

  dimension: is_sgp_express {
    type: yesno
    group_label: "SGP and PAYGROUP Flags"
    description: "TRUE indicates it is an entity migrated from Safeguard (SGP) system, entity type SGP Express"
    sql: ${TABLE}.is_sgp_express ;;
  }

##################
#----Contracts----#
##################

#{

  dimension: total_contracts_active {
    description: "Total number of active contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_total_contracts_active ;;
  }

  dimension: eor_contracts_active {
    description: "Total number of active contracts, only for EOR contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_eor_contracts_active ;;
  }

  dimension: milestone_contracts_active {
    description: "Total number of active contracts, only for milestone contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_milestone_contracts_active ;;
  }

  dimension: fixed_contracts_active {
    description: "Total number of active contracts, only for ongoing_time_based contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_fixed_contracts_active ;;
  }

  dimension: payg_contracts_active {
    description: "Total number of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_payg_contracts_active ;;
  }

  dimension: shielded_contracts_active {
    description: "Total number of active contracts, only for shielded contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_shielded_contracts_active ;;
  }

  dimension: gp_contracts_active {
    description: "Total number of active contracts, only for Global Payroll contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_gp_contracts_active ;;
  }

  dimension: peo_contracts_active {
    description: "Total number of active contracts, only for PEO contracts"
    type: number
    value_format_name: decimal_0
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_peo_contracts_active ;;
  }

  dimension: hris_contracts_active {
    group_label: "Active Contract Dimensions"
    description: "Total number of active contracts, only for HRIS contracts"
    type: number
    value_format_name: decimal_0
    sql:  ${TABLE}.count_hris_contracts_active ;;
  }

  dimension: premium_contracts_active {
    group_label: "Active Contract Dimensions"
    description: "Total number of active contracts, only for Premium IC contracts"
    type: number
    value_format_name: decimal_0
    sql:  ${TABLE}.count_total_contracts_active_w_premium ;;
  }

  dimension: eor_contracts_active_w_visa {
    type: number
    value_format_name: decimal_0
    description: "Total number of active contracts, only for EOR contracts with active work visa"
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_total_contracts_active_w_work_visa ;;
  }

  dimension: eor_contracts_active_w_mobility {
    type: number
    value_format_name: decimal_0
    description: "Total number of active contracts, only for EOR contracts with mobility"
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_eor_contracts_active_with_mobility ;;
  }

  dimension: eor_hourly_contracts_active {
    type: number
    value_format_name: decimal_0
    description: "Total number of active hourly EOR contracts"
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_hourly_eor_contracts_active ;;
  }

  dimension: usp_contracts_active {
    type: number
    value_format_name: decimal_0
    description: "Total number of active contracts, only for USP embedded contracts"
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_usp_contracts_active ;;
  }

  dimension: hris_not_lw_contracts_active {
    type: number
    value_format_name: decimal_0
    description: "Total number of active contracts, only for HRIS contracts with not light weight app experience"
    group_label: "Active Contract Dimensions"
    sql: ${TABLE}.count_hris_not_lw_contracts_active ;;
  }

  dimension: has_embedded_managed_experience_enabled {
    type: yesno
    description: "Indicates if the legal entity is a managed embedded payroll entity (not self served)."
    sql: ${TABLE}.has_embedded_managed_experience_enabled ;;
  }

  dimension: prism_client_id {
    type: string
    description: "PrismHR generated client id, can be null if the PrismHR sync is not executed or failed"
    sql: ${TABLE}.prism_client_id ;;
  }

#}


  ##### MEASURES #####

  measure: count_entities {
    type: count
    drill_fields: [legal_entity_name]
  }

  measure: count_distinct_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [organization_id,legal_entity_name,legal_entity_id,organization_id]
  }

  measure: entities_per_organization {
    type: number
    value_format: "0.00"
    sql: ${count_distinct_entities} / nullif(${count_distinct_organizations},0);;
  }

  measure: avg_credit_score_age_days {
    type: average
    sql: datediff(day, ${credit_score_updated_date}, current_date);;
    description: "The average diff between last date credit score updated and current date"
  }

  measure: median_credit_score_age_days {
    type: median
    sql: datediff(day, ${credit_score_updated_date}, current_date);;
    description: "The average diff between last date credit score updated and current date"
  }

}

view: fact_background_checks {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_background_checks
   -- if prod -- analytics.onboarding.fact_background_checks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:08/07/24;;
## Updated date:08/07/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: background_check_id {
    type: number
    sql: ${TABLE}.background_check_id ;;
    description: "Id for each record"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform"
  }

  dimension_group: contract_created_at {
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
    sql: ${TABLE}.contract_created_at ;;
    description: "Timestamp of contract creation"
  }

  dimension: minutes_to_complete {
    type: number
    sql: ${TABLE}.minutes_to_complete ;;
    description: "Minuted from BGC request to completion"
  }

  dimension: minutes_since_contract_creation {
    type: number
    sql: ${TABLE}.minutes_since_contract_creation ;;
    description: "Minutes from contract creation to BGC request"
  }

  dimension: grouped_time_since_contract_creation {
    type: string
    sql: ${TABLE}.grouped_time_since_contract_creation ;;
    description: "If the BGC was created more or less than 30 days after contract creation"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}.applicant_id ;;
    description: "Related profile id for background check applicant"
  }

  dimension: requester_id {
    type: number
    sql: ${TABLE}.requester_id ;;
    description: "Profile Id of the BGC requester"
  }

  dimension: background_check_account_id {
    type: number
    sql: ${TABLE}.background_check_account_id ;;
    description: "Unique Id for the record"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Related id to organization table"
  }

  dimension: invoicing_legal_entity_id {
    type: number
    sql: ${TABLE}.invoicing_legal_entity_id ;;
    description: "id for the requesting legal entity"
  }

  dimension: invoicing_team_id {
    type: number
    sql: ${TABLE}.invoicing_team_id ;;
    description: "id for the requesting team"
  }

  dimension: check_individual_item_id {
    type: number
    sql: ${TABLE}.check_individual_item_id ;;
    description: "Unique Id for the record"
  }

  dimension: package_id {
    type: number
    sql: ${TABLE}.package_id ;;
    description: "Unique ID for the record"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "Public Id of the record"
  }

  dimension: requested_check {
    type: string
    sql: ${TABLE}.requested_check ;;
    description: "Type of check requested"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Current contract status"
  }

  dimension: kind {
    type: string
    sql: ${TABLE}.kind ;;
    description: "Is it a Package or an Individual check"
  }

  dimension: candidate_country {
    type: string
    sql: ${TABLE}.candidate_country ;;
    description: "Country code of the BGC candidate"
  }

  dimension: individual_item_name {
    type: string
    sql: ${TABLE}.individual_item_name ;;
    description: "Name of the BGC individual item"
  }

  dimension: individual_item_third_party_name {
    type: string
    sql: ${TABLE}.individual_item_third_party_name ;;
    description: "Provider Name of the BGC individual item"
  }

  dimension: individual_item_provider {
    type: string
    sql: ${TABLE}.individual_item_provider ;;
    description: "Provider of the BGC individual item"
  }

  dimension: individual_item_country_code {
    type: string
    sql: ${TABLE}.individual_item_country_code ;;
    description: "Country Code of the BGC individual item"
  }

  dimension: individual_item_price {
    type: number
    sql: ${TABLE}.individual_item_price ;;
    description: "Price of the BGC individual item"
  }

  dimension: package_name {
    type: string
    sql: ${TABLE}.package_name ;;
    description: "BGC Package Name"
  }

  dimension: result {
    type: string
    sql: ${TABLE}.result ;;
    description: "BGC result"
  }

  dimension: third_party_status {
    type: string
    sql: ${TABLE}.third_party_status ;;
    description: "BGC status as defined by the third party operator"
  }

  dimension: package_provider {
    type: string
    sql: ${TABLE}.package_provider ;;
    description: "BGC Package third party provider"
  }

  dimension: package_custom_price {
    type: number
    sql: ${TABLE}.package_custom_price ;;
    description: "BGC Package custom price"
  }

  dimension: is_standalone {
    type: yesno
    sql: ${TABLE}.is_standalone ;;
    description: "Does the BGC have a contract id or not"
  }

  dimension_group: requested_at {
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
    sql: ${TABLE}.requested_at ;;
    description: "Timestamp of the request of the record"
  }

  dimension_group: completed_at {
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
    description: "Timestamp for the BGC being completed"
  }

  dimension_group: created_at {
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
    description: "Timestamp of record creation"
  }

  dimension_group: updated_at {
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
    description: "Timestamp of record last update"
  }

  dimension_group: approved_at {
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
    sql: ${TABLE}.approved_at ;;
    description: "Timestamp of record approval by the client"
  }

#}

}

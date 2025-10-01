view: rpt_us_clients {
  sql_table_name: 
   -- if dev -- dev_analytics.rpt_payments.rpt_us_clients
   -- if prod -- analytics.rpt_payments.rpt_us_clients
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:08/27/25;;
## Updated date:08/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization when registering on Deel platform"
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "The id of each legal entity in deal"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "The name of the legal entity"
  }

  dimension: postal_address_street {
    type: string
    sql: ${TABLE}.postal_address_street ;;
    description: "legal entity postal address street"
  }

  dimension: postal_address_city {
    type: string
    sql: ${TABLE}.postal_address_city ;;
    description: "legal entity postaladdress city"
  }

  dimension: postal_address_province {
    type: string
    sql: ${TABLE}.postal_address_province ;;
    description: "legal entity postal address province"
  }

  dimension: postal_address_country {
    type: string
    sql: ${TABLE}.postal_address_country ;;
    description: "legal entity postal address country"
  }

  dimension: sic_number {
    type: string
    sql: ${TABLE}.sic_number ;;
    description: "Standard Industrial Classification code identifying the industry of the legal entity."
  }

  dimension: industry {
    type: string
    sql: ${TABLE}.industry ;;
    description: "Description of the industry or economic activity."
  }

  dimension: ein_status {
    type: string
    sql: ${TABLE}.ein_status ;;
    description: "Shows the status of the Employer Identification Number. Can be: not_informed, dummy, likely_invalid, likely_valid."
  }

  dimension: ein {
    type: string
    sql: ${TABLE}.ein ;;
    description: "vat id"
  }

  dimension: has_ubo {
    type: yesno
    sql: ${TABLE}.has_ubo ;;
    description: "Indicates if an Ultimate Beneficial Owner (UBO), the person who ultimately owns or controls the company, has been identified."
  }

  dimension: wallet_status {
    type: string
    sql: ${TABLE}.wallet_status ;;
    description: "The status of the client-side business wallet: wallet_enabled, wallet_active, wallet_created, or no_wallet"
  }

  dimension: duns {
    type: string
    sql: ${TABLE}.duns ;;
    description: "legal entity registration number"
  }

  dimension: total_active_contractors {
    type: number
    sql: ${TABLE}.total_active_contractors ;;
    description: "Number of total active contractors for the client"
  }

  dimension: total_usc_wallet_enabled {
    type: number
    sql: ${TABLE}.total_usc_wallet_enabled ;;
    description: "Number of wallets enabled in the client"
  }

  dimension: is_active_in_alviere {
    type: yesno
    sql: ${TABLE}.is_active_in_alviere ;;
    description: "A boolean flag (True/False) that indicates if the legal entity received any payments via the Alviere payment provider within the specified date range."
  }

  dimension: is_exceeding_alviere_limits {
    type: yesno
    sql: ${TABLE}.is_exceeding_alviere_limits ;;
    description: "A boolean flag (True/False) that indicates if the entity had at least one payment that exceeded the Alviere single transaction limits ([$]250,000 for push payments, [$]2,500,000 for others)."
  }

  dimension: cdd_status {
    type: string
    sql: ${TABLE}.cdd_status ;;
    description: "record status"
  }

  dimension: cdd_type {
    type: string
    sql: ${TABLE}.cdd_type ;;
    description: "record type"
  }

  dimension: has_used_bank_transfer {
    type: yesno
    sql: ${TABLE}.has_used_bank_transfer ;;
    description: "Flags if the legal entity has used bank transfer payment method to pay for any invoice"
  }

  dimension: count_total_contracts_active {
    type: number
    sql: ${TABLE}.count_total_contracts_active ;;
    description: "Total number of active contracts"
  }

  dimension: count_eor_contracts_active {
    type: number
    sql: ${TABLE}.count_eor_contracts_active ;;
    description: "Total number of active contracts, only for EOR contracts"
  }

  dimension: count_milestone_contracts_active {
    type: number
    sql: ${TABLE}.count_milestone_contracts_active ;;
    description: "Total number of active contracts, only for milestone contracts"
  }

  dimension: count_fixed_contracts_active {
    type: number
    sql: ${TABLE}.count_fixed_contracts_active ;;
    description: "Total number of active contracts, only for ongoing_time_based contracts"
  }

  dimension: count_payg_contracts_active {
    type: number
    sql: ${TABLE}.count_payg_contracts_active ;;
    description: "Total number of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts"
  }

  dimension: count_shielded_contracts_active {
    type: number
    sql: ${TABLE}.count_shielded_contracts_active ;;
    description: "Total number of active contracts, only for shielded contracts"
  }

  dimension: count_hris_contracts_active {
    type: number
    sql: ${TABLE}.count_hris_contracts_active ;;
    description: "Total number of active contracts, only for HRIS contracts"
  }

  dimension: count_gp_contracts_active {
    type: number
    sql: ${TABLE}.count_gp_contracts_active ;;
    description: "Total number of active contracts, only for Global Payroll contracts"
  }

  dimension: count_peo_contracts_active {
    type: number
    sql: ${TABLE}.count_peo_contracts_active ;;
    description: "Total number of active contracts, only for PEO contracts"
  }

  dimension: count_total_contracts_active_w_work_visa {
    type: number
    sql: ${TABLE}.count_total_contracts_active_w_work_visa ;;
    description: "Total number of active contracts, only for EOR contracts with active work visa"
  }

  dimension: count_total_contracts_active_w_premium {
    type: number
    sql: ${TABLE}.count_total_contracts_active_w_premium ;;
    description: "Total number of active contracts, only for premium contracts"
  }

  dimension: count_eor_contracts_active_with_mobility {
    type: number
    sql: ${TABLE}.count_eor_contracts_active_with_mobility ;;
    description: "Total number of active contracts, only for EOR contracts with mobility"
  }

  dimension: count_hourly_eor_contracts_active {
    type: number
    sql: ${TABLE}.count_hourly_eor_contracts_active ;;
    description: "Total number of active hourly EOR contracts"
  }

  dimension: count_usp_contracts_active {
    type: number
    sql: ${TABLE}.count_usp_contracts_active ;;
    description: "Total number of active contracts, only for USP embedded contracts"
  }

  dimension: count_hris_not_lw_contracts_active {
    type: number
    sql: ${TABLE}.count_hris_not_lw_contracts_active ;;
    description: "Total number of active contracts, only for HRIS contracts with not light weight app experience"
  }

  measure: alviere_push_payment_amount {
    type: sum
    sql: ${TABLE}.alviere_push_payment_amount ;;
    description: "The total sum of payments in USD made via Alviere using a 'push' payment method within the specified date range."
  }

  measure: alviere_ach_payment_amount {
    type: sum
    sql: ${TABLE}.alviere_ach_payment_amount ;;
    description: "The total sum of payments in USD made via Alviere using an 'ACH' (Automated Clearing House) or non-push method within the specified date range."
  }

  measure: upcoming_usc_payment {
    type: sum
    sql: ${TABLE}.upcoming_usc_payment ;;
    description: "Total upcoming payments"
  }

  measure: usc_last_3_months_amount {
    type: sum
    sql: ${TABLE}.usc_last_3_months_amount ;;
    description: "Amount paid in the last 3 months"
  }

#}

}
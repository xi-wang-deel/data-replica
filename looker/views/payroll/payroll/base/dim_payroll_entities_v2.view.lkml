view: dim_payroll_entities_v2 {
  label: "dim_payroll_entities_v2"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.dim_payroll_entities_v2
   -- if prod -- analytics.payroll.dim_payroll_entities_v2
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 09/30/25;;
## Updated date: 09/30/25;;
## Description: 'View model with payroll entity metrics';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_legal_entity_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "The legal entity ID of the entity with a payroll settings created"
  }

  dimension: payroll_organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_organization_id ;;
    description: "The organization ID of the entity running the payroll"
  }

  dimension: first_payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.first_payroll_event_id ;;
    description: "The payroll cycle ID of the entity's first payroll cycle. Not all entities with settings created have a payroll cycle"
  }

  dimension: first_parallel_payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.first_parallel_payroll_event_id ;;
    description: "The payroll cycle ID of the entity's first parallel payroll cycle. Not all entities have a parallel cycle"
  }

  dimension: first_regular_payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.first_regular_payroll_event_id ;;
    description: "The payroll cycle ID of the entity's first regular payroll cycle. Not all entities with settings created have a regular payroll cycle"
  }

  dimension: last_payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.last_payroll_event_id ;;
    description: "The payroll cycle ID of the entity's last payroll cycle. Not all entities with settings created have a payroll cycle"
  }

  dimension: last_regular_payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.last_regular_payroll_event_id ;;
    description: "The payroll cycle ID of the entity's last regular payroll cycle. Not all entities with settings created have a payroll cycle"
  }

  dimension: expenses_categories_last_updated_by_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.expenses_categories_last_updated_by_id ;;
    description: "Profile id of the user who updated the last time expenses component mapping   "
  }

  dimension: peo__prism_client_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.peo__prism_client_id ;;
    description: "PrismHR generated client id, can be null if the PrismHR sync is not executed or failed"
  }

  dimension: payroll_legal_entity_name {
    type: string
    group_label: "Entity Fields"
    sql: ${TABLE}.payroll_legal_entity_name ;;
    description: "Payroll legal entity name"
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    group_label: "Entity Fields"
    sql: ${TABLE}.payroll_legal_entity_country_code ;;
    description: "Payroll legal entity country code in alpha-2 format"
  }

  dimension: active_payroll_type {
    type: string
    group_label: "Payroll Fields"
    sql: ${TABLE}.active_payroll_type ;;
    description: "The entity's payroll type active. An entity could not have more than one payroll type active at the same time"
  }

  dimension: non_active_payroll_type {
    type: string
    group_label: "Payroll Fields"
    sql: ${TABLE}.non_active_payroll_type ;;
    description: "String list of all inactive entity's payroll types"
  }

  dimension: payroll_legal_entity_payment_method {
    type: string
    group_label: "Payroll Fields"
    sql: ${TABLE}.payroll_legal_entity_payment_method ;;
    description: "The payment method of the payroll legal entity"
  }

  dimension: payroll_legal_entity_region {
    type: string
    group_label: "Payroll Fields"
    sql: ${TABLE}.payroll_legal_entity_region ;;
    description: "Payroll region of the payroll legal entity"
  }

  dimension: payroll_legal_entity_subregion {
    type: string
    group_label: "Payroll Fields"
    sql: ${TABLE}.payroll_legal_entity_subregion ;;
    description: "Payroll subregion of the payroll legal entity"
  }

  dimension: payroll_legal_entity_region_tier {
    type: string
    group_label: "Payroll Fields"
    sql: ${TABLE}.payroll_legal_entity_region_tier ;;
    description: "Payroll region tier of the payroll legal entity"
  }

  dimension: expenses_categories_last_updated_by_email {
    type: string
    group_label: "Expenses Fields"
    sql: ${TABLE}.expenses_categories_last_updated_by_email ;;
    description: "Email of the user who updated the last time expenses component mapping   "
  }

  dimension: expenses_categories_last_updated_by_name {
    type: string
    group_label: "Expenses Fields"
    sql: ${TABLE}.expenses_categories_last_updated_by_name ;;
    description: "Name of the user who updated the last time expenses component mapping   "
  }

  dimension: expenses_component_mapping_status {
    type: string
    group_label: "Expenses Fields"
    sql: ${TABLE}.expenses_component_mapping_status ;;
    description: "Current status for the categories mapping in expenses components. Can be MAPPED, UNMAPPED or PARTIAL   "
  }

  dimension: gp__pam_entity_ownership {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.gp__pam_entity_ownership ;;
    description: "The responsible for the entity cycles from now, which could be the PRM or PIM. It is the 'ownership' data point in PAM admin url, section GP ENTITIES.Only valide for GP, USP and PAYROLL_CONNECT entity types."
  }

  dimension: list_eor_prm_email {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.list_eor_prm_email ;;
    description: "The list of emails for EOR PRM values in PAM"
  }

  dimension: list_gp_prm_email {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.list_gp_prm_email ;;
    description: "The list of emails for GP PRM values in PAM"
  }

  dimension: list_prm_email {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.list_prm_email ;;
    description: "The list of emails for PRM values in PAM"
  }

  dimension: list_prm_backup_email {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.list_prm_backup_email ;;
    description: "The list of emails for PRM Backup values in PAM"
  }

  dimension: list_sgp_prm_email {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.list_sgp_prm_email ;;
    description: "The list of emails for SGP PRM values in PAM"
  }

  dimension: list_csm_email {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.list_csm_email ;;
    description: "The list of emails for CSM values in PAM"
  }

  dimension: list_peo_csm_email {
    type: string
    group_label: "PAM Fields"
    sql: ${TABLE}.list_peo_csm_email ;;
    description: "The list of emails for PEO CSM values in PAM"
  }

  dimension: list_tag_name {
    type: string
    group_label: "Admin Tag Fields"
    sql: ${TABLE}.list_tag_name ;;
    description: "The list of entity admin tags"
  }

  dimension: count_gp_contracts_active {
    type: number
    group_label: "Contract Fields"
    sql: ${TABLE}.count_gp_contracts_active ;;
    description: "Total number of active contracts, only for Global Payroll contracts"
  }

  dimension: count_peo_contracts_active {
    type: number
    group_label: "Contract Fields"
    sql: ${TABLE}.count_peo_contracts_active ;;
    description: "Total number of active contracts, only for PEO contracts"
  }

  dimension: count_eor_contracts_active {
    type: number
    group_label: "Contract Fields"
    sql: ${TABLE}.count_eor_contracts_active ;;
    description: "Total number of active contracts, only for EOR contracts"
  }

  dimension: count_expenses_categories_mapped {
    type: number
    group_label: "Expenses Fields"
    sql: ${TABLE}.count_expenses_categories_mapped ;;
    description: "Number of categories mapped for the payroll components   "
  }

  dimension: has_active_payroll_settings {
    type: yesno
    group_label: "Yes/No Fields"
    sql: ${TABLE}.has_active_payroll_settings ;;
    description: "TRUE if the payroll entity has at least one payroll settings active"
  }

  dimension: has_cycle_last_complete_day {
    type: yesno
    group_label: "Yes/No Fields"
    sql: ${TABLE}.has_cycle_last_complete_day ;;
    description: "TRUE if the payroll entity has a cycle created in the last complete day (yesterday). Does not mean the cycle is running, only means that is created"
  }

  dimension: has_g2n_cycle_last_complete_day {
    type: yesno
    group_label: "Yes/No Fields"
    sql: ${TABLE}.has_g2n_cycle_last_complete_day ;;
    description: "TRUE if the payroll entity has a cycle with G2N created in the last complete day (yesterday).
    It is a good dimension to identify if the entity has a cycle running in the actual date"
  }

  dimension: is_fx_config_enabled {
    type: yesno
    group_label: "Yes/No Fields"
    sql: ${TABLE}.is_fx_config_enabled ;;
    description: "TRUE indicates the entity could have FX operations in their payroll.
    The FX dimensions should be queried at cycle level in payroll cycle models"
  }

  dimension: first_cycle_start_date {
    type: date
    group_label: "Payroll Fields"
    sql: ${TABLE}.first_cycle_start_date ;;
    description: "The cycle start date of the entity's first cycle"
  }

  dimension: first_parallel_cycle_start_date {
    type: date
    group_label: "Payroll Fields"
    sql: ${TABLE}.first_parallel_cycle_start_date ;;
    description: "The cycle start date of the entity's first parallel cycle"
  }

  dimension: first_regular_cycle_start_date {
    type: date
    group_label: "Payroll Fields"
    sql: ${TABLE}.first_regular_cycle_start_date ;;
    description: "The cycle start date of the entity's first regular cycle"
  }

  dimension: last_cycle_start_date {
    type: date
    group_label: "Payroll Fields"
    sql: ${TABLE}.last_cycle_start_date ;;
    description: "The cycle start date of the entity's last cycle"
  }

  dimension: last_regular_cycle_start_date {
    type: date
    group_label: "Payroll Fields"
    sql: ${TABLE}.last_regular_cycle_start_date ;;
    description: "The cycle start date of the entity's last regular cycle"
  }

  dimension_group: payroll_entity_created_at {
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
    sql: ${TABLE}.payroll_entity_created_at ;;
    description: "Date when the entity was created in Deel database"
  }

  dimension_group: expenses_categories_last_updated_at {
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
    sql: ${TABLE}.expenses_categories_last_updated_at ;;
    description: "Timestamp when expenses component mapping has been updated for the last time"
  }

#}

}

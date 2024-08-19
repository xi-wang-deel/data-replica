view: equipment_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.equipment_activity
    -- if prod -- analytics.dbt_deel_extra.equipment_activity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:02/04/24;;
## Updated date:02/04/24;;
## Description:'Equipment activity table containing info for both hofy equipments and equipments provided by the client externally. Each row is: day + id of the equipment that was active on that day';;

#}

##################
#------SETS------#
##################

  set: hofy_details {
    fields: [
      hofy_equipment_id,
      delivered_at_raw,
      collection_requested_at_raw,
      hofy_equipment_created_at_raw,
      monthly_invoicing_start_date,
      hofy_equipment_contract_id,
      hofy_equipment_contract_type,
      hofy_organization_id
    ]
  }

  set: provided_equipment_details {
    fields: [
      provided_equipment_id,
      provided_equipment_created_at_raw,
      provided_equipment_ended_at_raw,
      provided_equipment_contract_id,
      provided_equipment_contract_type,
      provided_equipment_organization_id,
      provided_equipment_type
    ]
  }

  set: any_equipment_details {
    fields: [
      any_equipment_id,
      activated_at_raw,
      deactivated_at_raw,
      any_equipment_contract_id,
      any_equipment_contract_type,
      any_equipment_organization_id
    ]
  }

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: hofy_equipment_id {
    type: number
    group_label: "Hofy Equipments"
    sql: ${TABLE}.hofy_equipment_id ;;
    description: "ID of the Hofy equipment"
  }

  dimension: hofy_equipment_contract_id {
    type: number
    group_label: "Hofy Equipments"
    sql: ${TABLE}.hofy_equipment_contract_id ;;
    description: "ID of the contract connected to the Hofy equipment"
  }

  dimension: hofy_organization_id {
    type: number
    group_label: "Hofy Equipments"
    sql: ${TABLE}.hofy_organization_id ;;
    description: "Organization tied to the contract id"
  }

  dimension: provided_equipment_id {
    type: number
    group_label: "Provided Equipments"
    sql: ${TABLE}.provided_equipment_id ;;
    description: "Id of provided equipment contract"
  }

  dimension: provided_equipment_contract_id {
    type: number
    group_label: "Provided Equipments"
    sql: ${TABLE}.provided_equipment_contract_id ;;
    description: "Id of the contract"
  }

  dimension: provided_equipment_organization_id {
    type: number
    group_label: "Provided Equipments"
    sql: ${TABLE}.provided_equipment_organization_id ;;
    description: "Organization tied to the contract id"
  }

  dimension: any_equipment_id {
    type: number
    group_label: "Any Equipments"
    sql: ${TABLE}.any_equipment_id ;;
    description: "ID of any equipment (hofy or the provided equipment by the client)"
  }

  dimension: any_equipment_contract_id {
    type: number
    group_label: "Any Equipments"
    sql: ${TABLE}.any_equipment_contract_id ;;
    description: "Contract ID of any equipment (hofy or the provided equipment by the client)"
  }

  dimension: any_equipment_organization_id {
    type: number
    group_label: "Any Equipments"
    sql: ${TABLE}.any_equipment_organization_id ;;
    description: "Organization tied to the contract id"
  }

  dimension: hofy_equipment_contract_type {
    type: string
    group_label: "Hofy Equipments"
    sql: ${TABLE}.hofy_equipment_contract_type ;;
    description: "Contract type attached Hofy equipment"
  }

  dimension: provided_equipment_contract_type {
    type: string
    group_label: "Provided Equipments"
    sql: ${TABLE}.provided_equipment_contract_type ;;
    description: "Contract type attached provided equipment"
  }

  dimension: provided_equipment_type {
    type: string
    group_label: "Provided Equipments"
    sql: ${TABLE}.provided_equipment_type ;;
    description: "Type of the equipment agreement"
  }

  dimension: any_equipment_contract_type {
    type: string
    group_label: "Any Equipments"
    sql: ${TABLE}.any_equipment_contract_type ;;
    description: "Contract type attached provided or Hofy equipment"
  }

  dimension_group: date {
    type: time
    group_label: "Date Base"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    description: "Any day from 2022-01-01 until current date. Should be used to check the activity date concerned."
    sql: ${TABLE}.date ;;
  }

  dimension_group: delivered_at {
    type: time
    group_label: "Hofy Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.delivered_at ;;
    description: "Date when the Hofy equipment was delivered"
  }

  dimension_group: collection_requested_at {
    type: time
    group_label: "Hofy Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.collection_requested_at ;;
    description: "Date when the request to collect the Hofy equipment was requested"
  }

  dimension_group: hofy_equipment_created_at {
    type: time
    group_label: "Hofy Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.hofy_equipment_created_at ;;
    description: "Date when the Hofy equipment record was created"
  }

  dimension: monthly_invoicing_start_date {
    type: date
    group_label: "Hofy Equipments"
    sql: ${TABLE}.monthly_invoicing_start_date ;;
    description: "Date when the monthly invoicing for the Hofy equipment was started"
  }

  dimension_group: provided_equipment_ended_at {
    type: time
    group_label: "Provided Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.provided_equipment_ended_at ;;
    description: "Timestamp when the equipment usage ended. (Deactivation date)"
  }

  dimension_group: provided_equipment_created_at {
    type: time
    group_label: "Provided Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.provided_equipment_created_at ;;
    description: "Timestamp of provided equipment contract creation"
  }

  dimension_group: activated_at {
    type: time
    group_label: "Any Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Activation date of the equipment, either delivered at for Hofy or Created at for provided equipment"
  }

  dimension_group: deactivated_at {
    type: time
    group_label: "Any Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deactivated_at ;;
    description: "Deactivation date of the equipment, either collection requested at for Hofy or Ended at for provided equipment"
  }

#}

##################
#----MEASURES----#
##################

  measure: num_active_hofy_equipments {
    label: "# Active Hofy Equipments"
    type: count_distinct
    sql: ${hofy_equipment_id} ;;
    drill_fields: [hofy_details*]
  }

  measure: num_active_hofy_contracts {
    label: "# Active Hofy Contracts"
    type: count_distinct
    sql: ${hofy_equipment_contract_id} ;;
    drill_fields: [hofy_details*]
  }

  measure: num_active_provided_equipments {
    label: "# Active Provided Equipments"
    type: count_distinct
    sql: ${provided_equipment_id} ;;
    drill_fields: [provided_equipment_details*]
  }

  measure: num_active_provided_equipments_orgs {
    label: "# Active Orgs that Uses Provided Equipment"
    type: count_distinct
    sql: ${provided_equipment_organization_id} ;;
    drill_fields: [provided_equipment_details*]
  }

  measure: num_active_provided_equipment_contracts {
    label: "# Active Provided Equipment Contracts"
    type: count_distinct
    sql: ${provided_equipment_contract_id} ;;
    drill_fields: [provided_equipment_details*]
  }

  measure: num_active_any_equipment {
    label: "# Active Any Equipments"
    type: count_distinct
    sql: ${any_equipment_id} ;;
    drill_fields: [any_equipment_details*]
  }

  measure: num_active_any_equipment_contracts {
    label: "# Active Any Equipment Contracts"
    type: count_distinct
    sql: ${any_equipment_contract_id} ;;
    drill_fields: [any_equipment_details*]
  }

}

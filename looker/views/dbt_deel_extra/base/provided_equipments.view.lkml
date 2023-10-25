view: provided_equipments {
  sql_table_name: dbt_deel_extra.provided_equipments ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:10/24/23;;
## Updated date:10/24/23;;
## Description:'Data Owner: Isin Pesch, Contractor Data Team\n\nSlack Channel ID: C0609TD9C6N\n\nDEV Owner: Egor Yatsuk, Extra Team\n\nTable for storing information about provided equipments and their contracts.\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: "Unique key"
    sql: ${TABLE}.unique_key ;;
    description: "PK of the table"
  }

  dimension: equipment_id {
    type: number
    group_label: "Equipment details"
    sql: ${TABLE}.equipment_id ;;
    description: "PK of the table"
  }

  dimension: equipment_contract_id {
    type: number
    group_label: "Equipment contract details"
    sql: ${TABLE}.equipment_contract_id ;;
    description: "Id of provided equipment contract"
  }

  dimension: organization_id {
    type: number
    group_label: "Organization details"
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: contract_id {
    type: number
    group_label: "Contract details"
    sql: ${TABLE}.contract_id ;;
    description: "Id of the contract"
  }

  dimension: contract_type_group {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.contract_type_group ;;
    description: "Sub contract type:
    1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
    2. EOR: eor
    3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee"
  }

  dimension: contract_type_main {
    type: string
    group_label: "Contract details"
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS  "
  }

  dimension: is_shielded {
    type: yesno
    group_label: "Contract details"
    sql: ${TABLE}.is_shielded ;;
    description: "Boolean flag to identify if contract is shielded. Only IC contracts can be shielded. "
  }

  dimension: is_premium {
    type: yesno
    group_label: "Contract details"
    sql: ${TABLE}.is_premium ;;
    description: "Boolean showing whether deel premium feature is enabled  "
  }

  dimension: type {
    type: string
    group_label: "Equipment details"
    sql: ${TABLE}.type ;;
    description: "Type of the equipment"
  }

  dimension: model {
    type: string
    group_label: "Equipment details"
    sql: ${TABLE}.model ;;
    description: "Model of the equipment"
  }

  dimension: serial_number {
    type: string
    group_label: "Equipment details"
    sql: ${TABLE}.serial_number ;;
    description: "Serial number of the equipment"
  }

  dimension: note {
    type: string
    group_label: "Equipment details"
    sql: ${TABLE}.note ;;
    description: "Note about the equipment"
  }

  dimension: rejection_note {
    type: string
    group_label: "Equipment details"
    sql: ${TABLE}.rejection_note ;;
    description: "Note related to the rejection"
  }

  dimension: equipment_status {
    type: string
    group_label: "Equipment details"
    sql: ${TABLE}.equipment_status ;;
    description: "Current status of the equipment (shipment, supplied etc.)"
  }

  dimension: equipment_contract_status {
    type: string
    group_label: "Equipment contract details"
    sql: ${TABLE}.equipment_contract_status ;;
    description: "Status of the contract related to the provided equipment"
  }

  dimension: equipment_contract_type {
    type: string
    group_label: "Equipment contract details"
    sql: ${TABLE}.equipment_contract_type ;;
    description: "Type of the equipment agreement"
  }

  dimension: lost_notes {
    type: string
    group_label: "Equipment details"
    sql: ${TABLE}.lost_notes ;;
    description: "Notes about the lost equipment"
  }

  dimension: has_modification {
    type: yesno
    group_label: "Equipment details"
    sql: ${TABLE}.has_modification ;;
    description: "Boolean showing modification"
  }

  dimension: show_on_agreement {
    type: yesno
    group_label: "Equipment details"
    sql: ${TABLE}.show_on_agreement ;;
    description: "Should Equipment be present on Agreement document"
  }

  dimension: is_active {
    type: yesno
    group_label: "Equipment contract details"
    sql: ${TABLE}.is_active ;;
    description: "Whether the equipment contract is active or not"
  }

  dimension_group: created {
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
    group_label: "Equipment details"
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the equipment record is created"
  }

  dimension_group: equipment_contract_created {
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
    group_label: "Equipment contract details"
    sql: ${TABLE}.equipment_contract_created_at ;;
    description: "Timestamp of provided equipment contract creation"
  }

  dimension_group: updated {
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
    group_label: "Equipment details"
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the equipment record is updated"
  }

  dimension_group: deleted {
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
    group_label: "Equipment details"
    sql: ${TABLE}.deleted_at ;;
    description: "Timestamp when the equipment record is deleted"
  }

  dimension_group: lost {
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
    group_label: "Equipment details"
    sql: ${TABLE}.lost_at ;;
    description: "The date at which the equipment was lost"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

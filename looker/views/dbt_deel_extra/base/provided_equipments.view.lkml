view: provided_equipments {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.provided_equipments
    -- if prod -- analytics.dbt_deel_extra.provided_equipments
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:02/01/24;;
## Updated date:02/01/24;;
## Description:'Mart model for details of the provided equipments by the clients, latest snapshot by equipment ID. These are equipments that are not hofy.';;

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

  dimension: equipment_id {
    type: number
    primary_key: yes
    group_label: "Public Equipments"
    sql: ${TABLE}.equipment_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: organization_id {
    type: number
    group_label: "Public Equipments"
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization"
  }

  dimension: client_id {
    type: number
    group_label: "Public Equipments"
    sql: ${TABLE}.client_id ;;
    description: "Client FK"
  }

  dimension: device_id {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.device_id ;;
    description: "device short unique id for client ui"
  }

  dimension: contract_id {
    type: number
    group_label: "Equipment Contracts"
    sql: ${TABLE}.contract_id ;;
    description: "ID of the contract"
  }

  dimension: type {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.type ;;
    description: "Type of the equipment"
  }

  dimension: type_other {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.type_other ;;
    description: "Type of the equipment if it is not part of the predefined types (user input)"
  }

  dimension: model {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.model ;;
    description: "Model of the equipment"
  }

  dimension: serial_number {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.serial_number ;;
    description: "Serial number of the equipment"
  }

  dimension: note {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.note ;;
    description: "Note about the equipment"
  }

  dimension: status {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.status ;;
    description: "Current status of the equipment (shipment, supplied etc.)"
  }

  dimension: lost_notes {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.lost_notes ;;
    description: "Notes about the lost equipment"
  }

  dimension: kept_notes {
    type: string
    group_label: "Public Equipments"
    sql: ${TABLE}.kept_notes ;;
    description: "Notes for kept equipment"
  }

  dimension: equipment_usage_status {
    type: string
    group_label: "Equipment Usages"
    sql: ${TABLE}.equipment_usage_status ;;
    description: "Status of the equipment usage"
  }

  dimension: equipment_contract_status {
    type: string
    group_label: "Equipment Contracts"
    sql: ${TABLE}.equipment_contract_status ;;
    description: "Status of the contract related to the provided equipment"
  }

  dimension: worker_type {
    type: string
    group_label: "Equipment Contracts"
    sql: ${TABLE}.worker_type ;;
    description: "Worker type"
  }

  dimension: is_serial_generated {
    type: yesno
    group_label: "Public Equipments"
    sql: ${TABLE}.is_serial_generated ;;
    description: "Boolean showing whether the serial number is generated or modified by the system"
  }

  dimension: is_provided_equipment_active {
    type: yesno
    group_label: "Public Equipments"
    sql: ${TABLE}.is_provided_equipment_active ;;
    description: "Boolean showing whether the provided equipment is active at the moment"
  }

  dimension: is_equipment_contract_active {
    type: yesno
    group_label: "Equipment Contracts"
    sql: ${TABLE}.is_equipment_contract_active ;;
    description: "Boolean flag for is the equipment contract active"
  }

  dimension: is_modification {
    type: yesno
    group_label: "Equipment Usages"
    sql: ${TABLE}.is_modification ;;
    description: "Boolean showing whether there was modification"
  }

  dimension: show_on_agreement {
    type: yesno
    group_label: "Equipment Usages"
    sql: ${TABLE}.show_on_agreement ;;
    description: "Should Equipment present on Agreement document"
  }

  dimension_group: created_at {
    type: time
    group_label: "Public Equipments"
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
    description: "Timestamp when the equipment record is created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Public Equipments"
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
    description: "Timestamp when the equipment record is updated"
  }

  dimension_group: lost_at {
    type: time
    group_label: "Public Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.lost_at ;;
    description: "The date at which the equipment was lost"
  }

  dimension_group: kept_at {
    type: time
    group_label: "Public Equipments"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.kept_at ;;
    description: "Timestamp when the equipment was kept by the worker"
  }

  dimension_group: equipment_usage_created_at {
    type: time
    group_label: "Equipment Usages"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.equipment_usage_created_at ;;
    description: "Timestamp when the record was created"
  }

  dimension_group: equipment_contract_created_at {
    type: time
    group_label: "Equipment Contracts"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.equipment_contract_created_at ;;
    description: "Timestamp of provided equipment contract creation"
  }

  dimension_group: equipment_contract_effective_date {
    type: time
    group_label: "Equipment Contracts"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.equipment_contract_effective_date ;;
    description: "The date when the agreement becomes effective"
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

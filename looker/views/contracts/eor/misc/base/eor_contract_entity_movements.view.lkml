view: eor_contract_entity_movements {
  sql_table_name:
   -- if dev -- dev_analytics.eor.eor_contract_entity_movements
   -- if prod -- analytics.eor.eor_contract_entity_movements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:10/18/24;;
## Updated date:10/18/24;;
## Description:'Table containing data about entity movements and the contracts impacted. One row per contract per entity movement';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_entity_movement_item_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.contract_entity_movement_item_id ;;
    description: "Unique ID of the model; one per entity movement per contract"
    primary_key: yes
  }

  dimension: contract_entity_movement_id {
    type: string
    sql: ${TABLE}.contract_entity_movement_id ;;
    description: "Unique ID of the entity movement"
    hidden: yes
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "Unique ID of the EOR contract affected"
    hidden: yes
  }

  dimension: origin_legal_entity_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.origin_legal_entity_id ;;
    description: "Unique ID of the legal entity that is being moved from"
  }

  dimension: destination_legal_entity_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.destination_legal_entity_id ;;
    description: "Unique ID of the legal entity that is being moved to"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique ID of the organization that is making the legal entity movement"
    hidden: yes
  }

  dimension: requester_profile_id {
    type: number
    sql: ${TABLE}.requester_profile_id ;;
    description: "Unique ID of the profile that has requested the entity movement"
    hidden: yes
  }

  dimension: entity_agreement_template_instance_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.entity_agreement_template_instance_id ;;
    description: "Unique ID of the agreement template"
  }

  dimension: contract_entity_movement_status {
    label: "Status"
    type: string
    sql: ${TABLE}.contract_entity_movement_status ;;
    description: "Status of the entity movement; COMPLETED, AWAITING_SIGNATURE"
  }

  dimension: requester_name {
    group_label: "Requester"
    type: string
    sql: ${TABLE}.requester_name ;;
    description: "Name of the profile who requested the entity movement"
  }

  dimension: requester_email {
    group_label: "Requester"
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Email address of the profile who requested the entity movement"
  }

  dimension: origin_legal_entity_name {
    group_label: "Origin Legal Entity"
    type: string
    sql: ${TABLE}.origin_legal_entity_name ;;
    description: "Name of the legal entity that is being moved from"
  }

  dimension: destination_legal_entity_name {
    group_label: "Destination Legal Entity"
    type: string
    sql: ${TABLE}.destination_legal_entity_name ;;
    description: "Name of the legal entity that is being moved to"
  }

  dimension: origin_legal_entity_country {
    group_label: "Origin Legal Entity"
    type: string
    sql: ${TABLE}.origin_legal_entity_country ;;
    description: "Country of the legal entity that is being moved from"
  }

  dimension: destination_legal_entity_country {
    group_label: "Destination Legal Entity"
    type: string
    sql: ${TABLE}.destination_legal_entity_country ;;
    description: "Country of the legal entity that is being moved to"
  }

  dimension_group: completed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp when the entity movement was completed"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the entity movement was created"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the entity movement was updated"
    hidden: yes
  }

#}

}

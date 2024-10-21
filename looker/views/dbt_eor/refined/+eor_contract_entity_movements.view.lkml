include: "/looker/views/dbt_eor/base/eor_contract_entity_movements.view.lkml"
view: +eor_contract_entity_movements {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2024-10-18
## Updated date: 2024-10-18
## Description: Extends eor contract entity movements. One row per contract per entity movement


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_distinct_contracts {
    group_label: "Counts"
    description: "Count of unique contracts"
    type: count_distinct
    sql: ${eor_contract_id} ;;
  }

  measure: count_distinct_entity_movements {
    group_label: "Counts"
    description: "Count of unique entity movements"
    type: count_distinct
    sql: ${contract_entity_movement_id} ;;
  }

  measure: count_distinct_origin_entities {
    group_label: "Counts"
    description: "Count of unique entities that originated the movement"
    type: count_distinct
    sql: ${origin_legal_entity_id} ;;
  }

  measure: count_distinct_destination_entities {
    group_label: "Counts"
    description: "Count of unique entities were the destination of an entity movement"
    type: count_distinct
    sql: ${destination_legal_entity_id} ;;
  }

  measure: count_distinct_organizations {
    group_label: "Counts"
    description: "Count of unique organizations with entity movements"
    type: count_distinct
    sql: ${organization_id} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

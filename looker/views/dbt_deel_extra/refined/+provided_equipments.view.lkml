include: "/looker/views/dbt_deel_extra/base/provided_equipments.view.lkml"

view: +provided_equipments {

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
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      organization_id,
      equipment_status,
      equipment_contract_status,
      equipment_contract_created_date,
      equipment_contract_type,
      contract_type_group,
      contract_type_main,
      is_shielded,
      is_premium,
      is_active
    ]
  }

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

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct organizations"
  }


  measure: count_equipments {
    type: count_distinct
    sql: ${equipment_id} ;;
    drill_fields: [detail*]
    description: "Count distinct equipments"
  }


  measure: count_equipment_contracts {
    type: count_distinct
    sql: ${equipment_contract_id} ;;
    drill_fields: [detail*]
    description: "Count distinct equipment contracts"
  }


  measure: average_equipment_count_per_org {
    type:  average
    sql:  ${provided_equipment_count_per_org.provided_equipments_count_equipments} ;;
    description: "Average number of equipment per organization"
  }

  measure: average_equipment_count_per_contract {
    type:  average
    sql:  ${provided_equipment_count_per_contract.provided_equipments_count_equipments} ;;
    description: "Average number of equipment per contract (worker)"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

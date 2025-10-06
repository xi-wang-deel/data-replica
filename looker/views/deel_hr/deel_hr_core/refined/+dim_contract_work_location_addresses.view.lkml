include: "../base/dim_contract_work_location_addresses.view.lkml"
view: +dim_contract_work_location_addresses {



##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:05/15/25;;
## Updated date:05/15/25;;
## Description:'Refined view for main contract work location addresses table';;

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

    measure: count_address_changes {
      type: count_distinct
      sql: ${contract_work_location_address_id} ;;
      filters: [is_original_work_location_address: "No"]
      description: "Number of address changes"
    }
    measure: count_contracts {
      type: count_distinct
      sql: ${contract_id} ;;
      description: "Number of contracts"
    }
    measure: count_contracts_with_changed_address {
      type: count_distinct
      sql: ${contract_id} ;;
      filters: [is_original_work_location_address: "No"]
      description: "Number of contract with at least 1 address change"
    }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
  }

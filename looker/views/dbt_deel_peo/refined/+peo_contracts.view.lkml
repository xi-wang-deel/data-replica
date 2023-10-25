include: "/looker/views/dbt_deel_peo/base/peo_contracts.view.lkml"
view: +peo_contracts {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/25/23;;
## Updated date:10/25/23;;
## Description: This is refined view for PEO contracts model.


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
      deel_contract_id,
      deel_contract_oid,
      admin_dash_link,
      admin_contract_status,
      prism_contract_status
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

  measure: count_peo_contracts {
    type: count_distinct
    label: "Count PEO contracts"
    sql: ${deel_contract_id} ;;
    drill_fields: [detail*]
    description: "Count PEO contracts"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

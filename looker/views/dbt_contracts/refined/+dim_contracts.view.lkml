include: "/looker/views/dbt_contracts/base/dim_contracts.view.lkml"

view: +dim_contracts {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:18/12/23;;
## Updated date:18/12/23;;
## Description:'The derived view file for data at contract granularity';;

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

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [detail*]
    description: "Count distinct contracts"
  }


#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

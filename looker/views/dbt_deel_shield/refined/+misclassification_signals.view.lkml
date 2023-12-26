include: "/looker/views/dbt_deel_shield/base/misclassification_signals.view.lkml"

view: +misclassification_signals {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:11/17/23;;
## Description:'The measure for misclassification_signals view';;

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


  measure: count_misclassification_signals {
    type: count_distinct
    sql: ${misclassification_signal_id} ;;
    drill_fields: [detail*]
    description: "Count distinct misclassification signals"
  }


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

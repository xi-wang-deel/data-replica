include: "../base/fact_admin_payment_transaction_info.view.lkml"
view: +fact_admin_payment_transaction_info {


##################
#---VIEW ADMIN---#
##################

## Owner: Elia Ficapal
## Created date: 04/02/25
## Updated date: 04/02/25


##################
#---PARAMETERS---#
##################

#{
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

  dimension: is_not_fully_allocated {
    type: yesno
    sql: ${allocation_status} = 'PARTIALLY_ALLOCATED' OR ${allocation_status} = 'UNALLOCATED' OR ${allocation_status} is null;;
    description: "Indicates if the payment transaction has allocation_status in (PARTIALLY_ALLOCATED,UNALLOCATED) or null ."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  #### General ####
  #{


  measure: count {
    type: count
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

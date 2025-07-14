include: "../base/liquidity_eom_snapshot_lock.view.lkml"

view: +liquidity_eom_snapshot_lock {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-09-19
## Updated date: 2024-09-19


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

  dimension: is_snapshot_locked_date {
    type: yesno
    sql: iff(${snapshot_lock_date} = ${rpt_treasury_liquidity.saved_date}, true, false) ;;
    description: "True if the snapshot lock date is the same as the saved date in rpt_treasury_liquidity."
  }

#}

#################
#--- MEASURES ---#
#################

#{

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

include: "/looker/views/dbt_treasury/base/fact_treasury_reconciliations.view.lkml"

view: +fact_treasury_reconciliations {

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
    fields: [reconciliation_id, created_time, type, explanation, is_reconciled]
  }
#}

##################
#---DIMENSIONS---#
##################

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
  measure: count_reconciled {
    type: sum
    sql: case when ${is_reconciled} = true then 1 else 0 end ;;
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}

include: "../base/dim_floqast_reconciliations.view.lkml"

view: +dim_floqast_reconciliations {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Antonin Janmot' ;;
## Created date:2025/08/12;;
## Updated date:2025/08/12;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

############
#---SETS---#
############

  set: detail {
    fields: [
        floqast_reconciliation_id
    ]
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

#################
#--- MEASURES ---#
#################

    measure: count_reconciliations {
      type: count_distinct
      sql: ${floqast_reconciliation_id} ;;
      value_format_name: decimal_0
      description: "Count of checklists"
      drill_fields: [detail*]
    }

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

}
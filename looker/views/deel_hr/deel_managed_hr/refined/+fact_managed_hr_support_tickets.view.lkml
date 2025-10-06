include: "../base/fact_managed_hr_support_tickets.view.lkml"
view: +fact_managed_hr_support_tickets {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2024-12-14
## Updated date: 2024-12-14
## Description: model combining country activation and product activation level data.
## One row per country activation per product activation.
## If a product activation does not have any country activations, it will still be included.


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

  measure: count_distinct_support_tickets {
    type: count_distinct
    sql: ${managed_hr_support_ticket_id} ;;
    description: "Count of unique support tickets"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}


  include: "/looker/views/dbt_product/integrations/base/fact_gp_integration_syncs.view.lkml"
  view: +fact_gp_integration_syncs {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-03-11
## Updated date: 2024-03-11
## Description: This table returns GP integration sync events per day per external employee. It is designed to find GP sync errors of employees to report on outstanding (unresolved) errors over time.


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
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

  }

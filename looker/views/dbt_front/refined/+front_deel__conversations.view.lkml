include: "/looker/views/dbt_front/base/front_deel__conversations.view.lkml"
view: +front_deel__conversations {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb

## Created date: 2024-02-19

## Updated date: 2024-02-20

## Description: What is the purpose of this view?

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
  measure: unique_conversation_count {
    type: count_distinct
    sql: ${conversation_id} ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

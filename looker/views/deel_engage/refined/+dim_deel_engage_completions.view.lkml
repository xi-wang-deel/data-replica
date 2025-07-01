include: "../base/dim_deel_engage_completions.view.lkml"

view: +dim_deel_engage_completions {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PABLO MARTINEZ' ;;
## Created date:01/05/25;;
## Updated date:01/05/25;;
## Description:'';;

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

  measure: count_task_completions {
    type: count_distinct
    sql: CASE WHEN ${TABLE}.completable_type = 'JourneyStepItem' THEN ${TABLE}.completion_id END ;;
    description: "Count of Task completions"
  }

  measure: count_step_completions {
    type: count_distinct
    sql: CASE WHEN ${TABLE}.completable_type = 'JourneyStep' THEN ${TABLE}.completion_id END ;;
    description: "Count of Step completions"
  }

  measure: count_journey_completions {
    type: count_distinct
    sql: CASE WHEN ${TABLE}.completable_type = 'Journey' THEN ${TABLE}.completion_id END ;;
    description: "Count of Journey completions"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

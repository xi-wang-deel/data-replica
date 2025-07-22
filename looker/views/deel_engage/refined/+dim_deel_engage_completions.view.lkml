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

  dimension: completion_percentage_status {
    type: string
    sql: CASE WHEN ${TABLE}.percentage = 100 THEN 'Completed'
              WHEN ${TABLE}.percentage < 100 THEN 'In Progress'
              ELSE 'Not started' END;;
    html:
    {% if value == 'Completed' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'In Progress' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    description: "Completion status of the journey task or item"
  }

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

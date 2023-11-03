include: "/looker/views/dbt_eor/base/eor_employee_onboarding_escalations.view.lkml"
view: +eor_employee_onboarding_escalations {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:11/03/23;;
## Updated date:11/03/23;;
## Description: This table contains details on all events in which an onboarding flow was escalated from GSC to HRX.;;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    default_value: "Date"
  }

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

  dimension: dynamic_timeframe_escalated {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${escalation_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${escalation_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${escalation_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - escalation date."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    hidden: no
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

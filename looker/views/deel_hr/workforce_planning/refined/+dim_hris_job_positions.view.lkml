include: "../base/dim_hris_job_positions.view.lkml"
view: +dim_hris_job_positions {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:05/16/25;;
## Updated date:05/16/25;;
## Description:'';;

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

  measure: count_job_positions_with_active_integrations {
    type: count_distinct
    description: "Total count of job position integrations with any active ATS integrations."
  sql: ${job_position_id} ;;
  filters: [has_active_ats_integration: "Yes"]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{


#}

}

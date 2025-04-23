include: "../base/fact_mobility_process_stages.view.lkml"
view: +fact_mobility_process_stages {

##################
#------SETS------#
##################

#{

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: count {
    type: count
    description: "Count of all the stages"
  }

  measure: breached_stages {
    type: count_distinct
    sql: ${process_stage_id};;
    filters: [is_sla_breached: "Yes"]
    description: "How many broken SLAs we have per stage"
  }

}

include: "/looker/views/dbt_deel_framework/base/scope_of_work.view.lkml"

view: +scope_of_work {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:06/12/23;;
## Updated date:06/12/23;;
## Description:'The extension of scope of work view file';;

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

  measure: count_sows {
    type: count_distinct
    sql: ${scope_of_work_id} ;;
    drill_fields: [detail*]
    description: "Count distinct scope of work"
  }

  measure: count_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct profiles. Contractors who created the sow"
  }

  measure: count_team_ids {
    type: count_distinct
    sql: ${team_id} ;;
    drill_fields: [detail*]
    description: "Count distinct team ids. Clients who created the sow"
  }


  measure: count_creator_profile_id {
    type: count_distinct
    sql: ${creator_profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct creator profiles"
  }


  measure: count_updater_profile_id {
    type: count_distinct
    sql: ${updater_profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct updater profiles"
  }


#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

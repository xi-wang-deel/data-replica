include: "/looker/views/dbt_eor/base/eor_amendment_settings_changelog_snapshot.view.lkml"
view: +eor_amendment_settings_changelog_snapshot {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH WEBB' ;;
## Created date:11/07/24;;
## Updated date:11/07/24;;
## Description: This table extends eor_amendment_settings_changelog_snapshot and contains a log of all changes made to EOR amendment settings;;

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
      setting_created_at_time,
      setting_country,
      item,
      setting_type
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
  measure: count_distinct_setting_type {
    type: count_distinct
    sql: ${setting_type} ;;
    description: "Number of distinct setting types (should be maximum 2). Can be used to indicate if setting type has changed."
    drill_fields: [detail*]
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

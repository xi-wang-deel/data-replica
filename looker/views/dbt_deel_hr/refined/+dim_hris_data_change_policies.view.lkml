include: "/looker/views/dbt_deel_hr/base/dim_hris_data_change_policies.view.lkml"
view: +dim_hris_data_change_policies {



##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:11/27/24;;
## Updated date:11/27/24;;
## Description:'Refined view for main hris data changes policies table';;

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

    measure: count_organizations {
      type: count_distinct
      sql: ${organization_id} ;;
      drill_fields: [detail*]
      description: "Count distinct organizations"
    }
    measure: count_fields {
      type: count_distinct
      sql: ${organization_id} ;;
      drill_fields: [detail*]
      description: "Count distinct fields the data change policies apply to"
    }
    measure: count_data_change_policies {
      type: count_distinct
      sql: ${organization_id} ;;
      drill_fields: [detail*]
      description: "Count distinct data change policies"
    }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
  }

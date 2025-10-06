include: "../base/fact_deel_hr_analytics_custom_tiles.view.lkml"

view: +fact_deel_hr_analytics_custom_tiles {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:10/06/25;;
## Updated date:10/06/25;;
## Description:'Refined View for Analytics 2.0 Custom Reports / Tiles.';;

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
    fields: [profile_id,organization_id,active_type,data_model,name,is_favorite]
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

  measure: count_custom_tiles {
    type: count_distinct
    sql: ${custom_tile_id} ;;
    drill_fields: [detail*]
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of the organizations."
  }

  measure: count_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct of the profiles that created at least 1 custom tile."
  }

  measure: count_data_models {
    type: count_distinct
    sql: ${data_model} ;;
    drill_fields: [detail*]
    description: "Count distinct of the data models on which the custom tiles are based."
  }

  measure: count_favorite_custom_tiles {
    type: count_distinct
    sql: ${custom_tile_id} ;;
    drill_fields: [detail*]
    filters: [is_favorite: "Yes"]
    description: "Count distinct of the custom tiles that were markes as favorite by any user."
  }

  measure: data_models_list {
    type: list
    list_field: data_model
    description: "List of the unique Data Models present in the selected custom tiles."
  }

  measure: sum_custom_report_views {
    type: sum
    sql: ${total_views} ;;
    drill_fields: [detail*]
    description: "Total number of times the report was viewed in the last 365 days."
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

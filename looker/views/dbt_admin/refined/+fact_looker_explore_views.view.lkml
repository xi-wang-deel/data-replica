include: "/looker/views/dbt_admin/base/fact_looker_explore_views.view.lkml"

view: +fact_looker_explore_views {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker Explores view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [model_name, explore_name, view_name, view_label, view_original_name, relationship, sql_on, join_type]
  }

#}

##################
#---PARAMETERS---#
##################

#{

#}

##################
#---DIMENSIONS---#
##################


##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

#}


}

include: "/looker/views/dbt_admin/base/fact_looker_dashboard_element_fields.view.lkml"

view: +fact_looker_dashboard_element_fields {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker Dashboards Visuals Usage Fields view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [dashboard_id, dashboard_element_id, query_model, query_explore, element_title, query_fields, field_usage_category]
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

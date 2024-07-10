include: "/looker/views/dbt_admin/base/fact_looker_dashboard_elements.view.lkml"


view: +fact_looker_dashboard_elements {
  ##################
#------SETS------#
##################

#{

  set: detail {
    fields: [fact_dashboard_components.dashboard_title, dashboard_element_id, element_title, element_note_text]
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

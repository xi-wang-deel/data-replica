include: "/looker/views/dbt_admin/base/fact_looker_dashboard_elements.view.lkml"


view: +fact_looker_dashboard_elements {
  ##################
#------SETS------#
##################

#{

  set: detail {
    fields: [dashboard_id, dashboard_element_id, element_title, element_note_text, element_note_state, element_note_display_location]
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

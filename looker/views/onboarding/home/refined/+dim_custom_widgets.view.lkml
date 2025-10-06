
include: "../base/dim_custom_widgets.view.lkml"
view: +dim_custom_widgets {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
    custom_widget_id,
    widget_name
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that are using Custom Widgets"
  }

  measure: number_custom_widgets {
    type: count_distinct
    sql: ${custom_widget_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Documents that are required for each organization"
  }

}

include: "../base/fact_custom_widgets.view.lkml"
view: +fact_custom_widgets {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
    profile_id,
    user_id,
    organization_id,
    widget_order,
    mobile_order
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

  measure: total_custom_widgets {
    type: count_distinct
    sql: ${unique_key} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of widgets positioned by users"
  }

  measure: average_widget_order {
    type: average
    sql: ${widget_order} ;;
    drill_fields: [detail*]
    description: "Measure for average position of the widget in the home page"
  }

  measure: average_widget_mobile_order {
    type: average
    sql: ${mobile_order} ;;
    drill_fields: [detail*]
    description: "Measure for average position of the widget in the mobile home page"
  }

}
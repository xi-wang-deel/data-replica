include: "/looker/views/dbt_success/base/gainsight_call_to_action.view.lkml"

view: +gainsight_call_to_action {


##################
#----MEASURES----#
##################

#{

  measure: count_overdue_ctas {
    label: "Count Cta Overdue"
    type: count
    filters: [is_overdue: "yes"]
    drill_fields: [detail*]
  }

#}

}

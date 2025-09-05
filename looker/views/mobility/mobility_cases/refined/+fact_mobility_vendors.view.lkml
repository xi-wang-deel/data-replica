include: "../base/fact_mobility_vendors.view.lkml"
view: +fact_mobility_vendors {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [vendor_name,
    vendor_id,
    onboarding_status,
    vendor_last_login_date]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: is_onboarded {
    type: yesno
    sql: ${onboarding_status} = 'onboarded';;
    description: "Boolean for the vendor having onboarded"
  }

  dimension: is_active_last_30_days {
    type: yesno
    sql: ${vendor_last_login_date} > current_date - 30 ;;
    description: "Boolean for the vendor having logged in the past 30 days"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_invited_vendors {
    type: count_distinct
    sql: ${vendor_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number invited vendors"
  }

  measure: number_onboarded_vendors {
    type: count_distinct
    sql: ${vendor_id} ;;
    filters: [is_onboarded: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of onboarded vendors"
  }

  measure: number_active_vendors {
    type: count_distinct
    sql: ${vendor_id} ;;
    filters: [is_active_last_30_days: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number active vendors in the past 30 days"
  }


}

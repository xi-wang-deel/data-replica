include: "../base/mobile_app_metrics_daily.view.lkml"
view: +mobile_app_metrics_daily {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [report_date,
            store]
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

#{

  measure: total_logins {
    type: sum
    sql: ${number_logins} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of logins"
  }

  measure: total_mobile_2fa_logins {
    type: sum
    sql: ${number_mobile_2fa_logins} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of logins through 2FA"
  }

  measure: total_mobile_qr_logins {
    type: sum
    sql: ${number_mobile_qr_logins} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of logins through QR scan code"
  }

  measure: total_reviews {
    type: sum
    sql: ${number_reviews} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of reviews"
  }

  measure: sum_of_rating {
    type: sum
    sql: ${total_rating} ;;
    drill_fields: [detail*]
    description: "Sum of all the 1 to 5 ratings so we can perform averages, do not use as a measure by itself"
  }

  measure: total_downloads {
    type: sum
    sql: ${number_downloads} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of downloads"
  }

  measure: total_uninstalls {
    type: sum
    sql: ${number_uninstalls} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of uninstalls"
  }

  measure: total_crashes {
    type: sum
    sql: ${number_crashes} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of crashes"
  }

  measure: average_rating {
    sql: ${sum_of_rating} / ${total_reviews} ;;
    drill_fields: [detail*]
    description: "Average rating from 1 to 5"
  }

}

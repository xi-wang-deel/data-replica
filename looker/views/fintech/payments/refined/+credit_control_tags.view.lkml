include: "../base/credit_control_tags.view.lkml"

view: +credit_control_tags {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 2025-03-05
## Updated date: 2025-03-05


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
dimension: days_past_tag_created {
  type: number
  sql: datediff(day, ${created_date}, ${overdue_invoices.reporting_date}) ;;
  description: "The number of days between tag created date and overdue invoices reporting date"
}

dimension: days_past_tag_updated {
  type: number
  sql: datediff(day, ${updated_date}, ${overdue_invoices.reporting_date}) ;;
  description: "The number of days between tag created date and overdue invoices reporting date"
}

dimension: is_updated {
  type: yesno
  sql: ${created_date} != ${updated_date};;
  description: "True if tag created date != updated date"
}

dimension: is_breached_screening_sla {
  type: yesno
  sql: ${next_screening_raw} < current_timestamp ;;
  description: "True if tag wasn't reviewed before screening SLA"
}

dimension_group: next_screening {
  type: time
  timeframes: [
    raw,
    time,
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: dateadd(hour, ${screening_cadence_in_hours}, ${updated_date});;
  description: "Timestamp when the tag has to be screened by CC team."
}


#}

#################
#--- MEASURES ---#
#################

#{

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}

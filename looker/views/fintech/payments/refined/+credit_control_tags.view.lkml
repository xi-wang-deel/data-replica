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

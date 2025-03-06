include: "../base/fact_growth_leads.view.lkml"
view: +fact_growth_leads {

##################
#------SETS------#
##################

#{

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{
#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count_lead_emails {
    type: count_distinct
    sql: ${contact_email} ;;
    description: "Count unique emails from leads"
  }
}

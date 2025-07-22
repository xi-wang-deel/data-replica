include: "../base/fact_compliance_newsletter_subscriptions.view.lkml"
view: +fact_compliance_newsletter_subscriptions {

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

    measure: count_prospects_subscribed {
      type: count_distinct
      sql: ${compliance_newsletter_user_id} ;;
      description: "Count unique prospects subscribers to compliance newsletter."
    }

    measure: count_clients_subscribed {
      type: count_distinct
      sql: ${profile_id} ;;
      description: "Count unique prospects subscribers to compliance newsletter."
    }
}

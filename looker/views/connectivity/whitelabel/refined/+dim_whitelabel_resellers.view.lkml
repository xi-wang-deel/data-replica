include: "../base/dim_whitelabel_resellers.view.lkml"
view: +dim_whitelabel_resellers {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-07-22
## Updated date: yyyy-mm-dd


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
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

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations"
  }

  measure: count_resellers {
    type: count_distinct
    filters: [client_category: "reseller only, white-label reseller"]
    sql: ${organization_id} ;;
    description: "Count distinct number of reseller organizations"
  }

  measure: count_resellers_only_orgs {
    type: count_distinct
    filters: [client_category: "reseller only"]
    sql: ${organization_id} ;;
    description: "Count distinct number of reseller only organizations"
  }

  measure: count_white_label_orgs {
    type: count_distinct
    filters: [is_whitelabel_enabled: "yes"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations enabled white label"
  }

  measure: count_white_label_reseller_orgs {
    type: count_distinct
    filters: [client_category: "white-label reseller"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations that are white-label reseller"
  }

  measure: count_white_label_only_orgs {
    type: count_distinct
    filters: [client_category: "white-label only"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations that are white label only"
  }



#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

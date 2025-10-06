include: "../base/fact_partner_portal_relationships.view.lkml"
view: +fact_partner_portal_relationships {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2025-04-25
## Updated date: 2025-04-25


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

  measure: count_partner_organizations {
    type: count_distinct
    sql: ${partner_organization_id} ;;
    description: "Count distinct number of partner organizations"
  }

  measure: count_client_organizations {
    type: count_distinct
    sql: ${client_organization_id} ;;
    description: "Count distinct number of client organizations"
  }

  measure: sum_clients_managed_by_partner {
    type: sum_distinct
    sql: ${client_organization_id} ;;
    sql_distinct_key: ${partner_organization_id};;
    description: "Count distinct number of client organizations"
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

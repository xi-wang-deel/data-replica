include:  "/looker/views/dbt_product/whitelabel/base/dim_whitelabel_resellers.view.lkml"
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

  measure: count_resellers {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct number of reseller organizations"
  }

  measure: count_white_label_orgs {
    type: count_distinct
    filters: [is_whitelabel_enabled: "yes"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations enabled white label"
  }



#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

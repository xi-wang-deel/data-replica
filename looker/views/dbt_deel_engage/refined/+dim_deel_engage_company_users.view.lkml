include: "/looker/views/dbt_deel_engage/base/dim_deel_engage_company_users.view.lkml"

view: +dim_deel_engage_company_users {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:06/04/24;;
## Updated date:06/04/24;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
    ]
  }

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

  measure: count_distinct_company_user_id {
    type: count_distinct
    label: "Count distinct - Workers"
    sql: ${company_user_id} ;;
    drill_fields: [detail*]
    description: "Count distinct user company ids. The company id is the unique id a User has for every company. One user_id can have multiple user_company_ids"
  }


  measure: count_distinct_company_id {
    type: count_distinct
    label: "Count distinct - Organizations"
    sql: ${company_id} ;;
    drill_fields: [detail*]
    description: "The the companies with users attached to them"
  }

  measure: count_distinct_user_id {
    type: count_distinct
    label: "Count distinct - Users"
    sql: ${user_id} ;;
    drill_fields: [detail*]
    description: "One user can have multiple company user ids. Every company id corresponds to a separate company the user might have an account to."
  }


#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

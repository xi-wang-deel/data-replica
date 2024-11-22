include: "/looker/views/dbt_product/notifications/base/fact_push_notification_tokens.view.lkml"
view: +fact_push_notification_tokens {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 2024-11-22
## Updated date: 2024-11-22
## Description:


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


##################
#---DIMENSIONS---#
##################

#{

#}

##################
#----MEASURES----#
##################

#{
  measure: count_distinct_devices {
    type: count_distinct
    description: "count distinct devices"
    sql: ${device_id};;
 }

#}

}

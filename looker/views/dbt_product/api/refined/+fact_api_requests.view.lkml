include:  "/looker/views/dbt_product/api/base/fact_api_requests.view.lkml"
view: +fact_api_requests {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-04-24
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

  dimension: is_2xx_status_code {
    type: yesno
    sql: ${TABLE}.status_code like '2%';;
    description: "Is Status code of the request are 2xx "
  }

  dimension: is_4xx_status_code {
    type: yesno
    sql: ${TABLE}.status_code like '4%';;
    description: "Is Status code of the request are 4xx "
  }

  dimension: is_5xx_status_code {
    type: yesno
    sql: ${TABLE}.status_code like '5%';;
    description: "Is Status code of the request are 5xx "
  }



#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_requests {
    type: count_distinct
    sql: ${request_id} ;;
    description: "Count number of requests"
  }

  measure: count_2xx_requests {
    type: count_distinct
    group_label: "status code count"
    sql: ${request_id} ;;
    description: "Count number of 2xx status code requests"
  }

  measure: count_4xx_requests {
    type: count_distinct
    group_label: "status code count"
    sql: ${request_id} ;;
    description: "Count number of 4xx status code requests"
  }

  measure: count_5xx_requests {
    type: count_distinct
    group_label: "status code count"
    sql: ${request_id} ;;
    description: "Count number of 5xx status code requests"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

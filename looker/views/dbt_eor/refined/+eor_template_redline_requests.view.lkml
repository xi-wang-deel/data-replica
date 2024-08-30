include: "/looker/views/dbt_eor/base/eor_template_redline_requests.view.lkml"

view: +eor_template_redline_requests {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2024-08-29
## Updated date: 2024-08-29
## Description: Expand on EOR Template Redline Requests base view.
##              Table containing data of each template redline request and its associated items. One row per redline request x item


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
  measure: count_distinct_redline_requests {
    type: count_distinct
    sql: ${template_redline_request_id} ;;
    description: "Number of unique redline requests"
  }

  measure: count_distinct_redline_request_items {
    type: count_distinct
    sql: ${template_redline_request_item_id} ;;
    description: "Number of unique redline request items"
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql: ${creator_organization_id} ;;
    description: "Number of unique organizations creating redline requests"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

include: "../base/fact_knowledge_page_views_daily.view.lkml"
view: +fact_knowledge_page_views_daily {

## Owner:'MARCO_MONG' ;;
## Created date:07/11/25;;
## Updated date:07/11/25;;
## Description:'Extended knowledge pages views daily view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [reporting_date,page_id,channel,origin, page_title, page_description, sum_page_view
             ]
  }

#}

#######################
#------PARAMETERS-----#
#######################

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

  measure: sum_page_view {
    type: sum
    sql: ${page_view_count} ;;
    drill_fields: [detail*]
    description: "Total aggregated page views in admin for the user for the time period."
  }

  measure: sum_external_page_view {
    type: sum
    sql: ${page_view_count} ;;
    filters: [origin: "external"]
    drill_fields: [detail*]
    description: "Total aggregated page views for external for the user for the time period. i.e. knowledge hub"
  }

  measure: sum_internal_page_view {
    type: sum
    sql: ${page_view_count} ;;
    filters: [origin: "internal"]
    drill_fields: [detail*]
    description: "Total aggregated page views for internal for the user for the time period. i.e. wiki, admin, extension"
  }

  measure: sum_admin_page_view {
    type: sum
    sql: ${page_view_count} ;;
    filters: [channel: "admin"]
    drill_fields: [detail*]
    description: "Total aggregated page views in admin for the user for the time period."
  }

  measure: sum_wiki_page_view {
    type: sum
    sql: ${page_view_count} ;;
    filters: [channel: "wiki"]
    drill_fields: [detail*]
    description: "Total aggregated page views in wiki for the user for the time period."
  }

   measure: sum_knowledge_hub_view {
    type: sum
    sql: ${page_view_count} ;;
    filters: [channel: "knowledge_hub"]
    drill_fields: [detail*]
    description: "Total aggregated page views in knowledge hub for the user for the time period."
  }

#}

 }

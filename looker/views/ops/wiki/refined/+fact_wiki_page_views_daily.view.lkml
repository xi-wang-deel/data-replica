include: "../base/fact_wiki_page_views_daily.view.lkml"

view: +fact_wiki_page_views_daily {

## Owner:'MARCO_MONG' ;;
## Created date:07/11/25;;
## Updated date:07/11/25;;
## Description:'Extended wiki pages views daily view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [reporting_date,page_id,event_source,page_title,page_description,
             total_user_page_views_in_admin,total_user_page_views_in_extension,total_user_page_views_in_wiki,
             total_user_page_views]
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

  measure: sum_admin_page_view {    
    type: sum
    sql: ${page_view_count} ;;
    filters: [event_source: "admin"]
    drill_fields: [detail*]
    description: "Total aggregated page views in admin for the user for the time period."
  }

  measure: sum_wiki_page_view {    
    type: sum
    sql: ${page_view_count} ;;
    filters: [event_source: "wiki"]
    drill_fields: [detail*]
    description: "Total aggregated page views in admin for the user for the time period."
  }
  
#}

 }

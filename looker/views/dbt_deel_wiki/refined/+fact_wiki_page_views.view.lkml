include: "/looker/views/dbt_deel_wiki/base/fact_wiki_page_views.view.lkml"

view: +fact_wiki_page_views {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended wiki pages views view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [fact_wiki_pages.page_id_link, fact_wiki_pages.page_title, fact_wiki_pages.owner_group_name, fact_wiki_pages.owner_name, page_viewer_name, last_viewed_by_user_at_date, sum_total_user_page_views,
            sum_total_user_page_views_in_admin, sum_total_user_page_views_in_extension, sum_total_user_page_views_in_wiki]
  }

#}

#######################
#------PARAMETERS-----#
#######################

#{

parameter: timeframe_picker {
  label: "Date Aggregation"
  description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations (Date, Week, Month, etc)"
  type: string
  allowed_value: { value: "Date" }
  allowed_value: { value: "Week" }
  allowed_value: { value: "Month" }
  allowed_value: { value: "Quarter" }
  default_value: "Date"
}

dimension: dynamic_timeframe_last_viewed_by_user {
  type: string
  description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the moment the User Last View occurred"
  sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${last_viewed_by_user_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${last_viewed_by_user_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${last_viewed_by_user_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${last_viewed_by_user_at_quarter})
    END ;;
}

#}

##################
#---DIMENSIONS---#
##################

  dimension: is_total_user_page_views_in_admin_more_than_0 {
    hidden: yes
    type: yesno
    sql: ${total_user_page_views_in_admin} > 0 ;;
    description: "Flags if total views in admin is higher than 0"
  }

dimension: is_total_user_page_views_in_extension_more_than_0 {
  hidden: yes
  type: yesno
  sql: ${total_user_page_views_in_extension} > 0 ;;
  description: "Flags if total views in extensions is higher than 0"
}

  dimension: is_total_user_page_views_in_wiki_more_than_0 {
    hidden: yes
    type: yesno
    sql: ${total_user_page_views_in_wiki} > 0 ;;
    description: "Flags if total views in wiki is higher than 0"
  }

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: sum_total_user_page_views_in_admin {
    label: "Total User views in Admin"
    type: sum
    sql: ${total_user_page_views_in_admin} ;;
    filters: [is_total_user_page_views_in_admin_more_than_0: "Yes"]
    drill_fields: [detail*]
    description: "Total aggregated page views in admin for the user"
  }

  measure: sum_total_user_page_views_in_extension {
    label: "Total User views in Extension"
    type: sum
    sql: ${total_user_page_views_in_extension} ;;
    filters: [is_total_user_page_views_in_extension_more_than_0: "Yes"]
    drill_fields: [detail*]
    description: "Total aggregated page views in Extension for the user"
  }

  measure: sum_total_user_page_views_in_wiki {
    label: "Total User views in Wiki"
    type: sum
    sql: ${total_user_page_views_in_wiki} ;;
    filters: [is_total_user_page_views_in_wiki_more_than_0: "Yes"]
    drill_fields: [detail*]
    description: "Total aggregated page views in Wiki for the user"
  }

  measure: sum_total_user_page_views {
    label: "Total User views"
    type: sum
    sql: (${total_user_page_views_in_admin}+ ${total_user_page_views_in_extension} + ${total_user_page_views_in_wiki});;
    drill_fields: [detail*]
    description: "Total aggregated page views in any format for the user"
  }

#}

 }

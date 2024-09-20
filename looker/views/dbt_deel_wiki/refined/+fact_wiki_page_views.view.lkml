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
  label: "Timeframe Aggregation"
  type: string
  allowed_value: { value: "Date" }
  allowed_value: { value: "Week" }
  allowed_value: { value: "Month" }
  allowed_value: { value: "Quarter" }
  default_value: "Date"
  description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
}

dimension: dynamic_timeframe_last_viewed_by_user {
  label: "Last Viewed by User Dynamic Timeframe"
  group_label: "2 - Last Viewed by User At Timeframes"
  type: string
  sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${last_viewed_by_user_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${last_viewed_by_user_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${last_viewed_by_user_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${last_viewed_by_user_at_quarter})
    END ;;
  description: "Dynamic field that allows diverse timeframes agregation for the field last_viewed_by_user_at. Insert the Timeframe Aggregation Filter to make it work"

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
    label: "Admin #"
    group_label: "Total User Views"
    type: sum
    sql: ${total_user_page_views_in_admin} ;;
    filters: [is_total_user_page_views_in_admin_more_than_0: "Yes"]
    drill_fields: [detail*]
    description: "Total aggregated page views in admin for the user"
  }

  measure: sum_total_user_page_views_in_extension {
    label: "Extension #"
    group_label: "Total User Views"
    type: sum
    sql: ${total_user_page_views_in_extension} ;;
    filters: [is_total_user_page_views_in_extension_more_than_0: "Yes"]
    drill_fields: [detail*]
    description: "Total aggregated page views in Extension for the user"
  }

  measure: sum_total_user_page_views_in_wiki {
    label: "Wiki #"
    group_label: "Total User Views"
    type: sum
    sql: ${total_user_page_views_in_wiki} ;;
    filters: [is_total_user_page_views_in_wiki_more_than_0: "Yes"]
    drill_fields: [detail*]
    description: "Total aggregated page views in Wiki for the user"
  }

  measure: sum_total_user_page_views {
    label: "Total #"
    group_label: "Total User Views"
    type: sum
    sql: (${total_user_page_views_in_admin}+ ${total_user_page_views_in_extension} + ${total_user_page_views_in_wiki});;
    drill_fields: [detail*]
    description: "Total aggregated page views in any format for the user"
  }

#}

 }

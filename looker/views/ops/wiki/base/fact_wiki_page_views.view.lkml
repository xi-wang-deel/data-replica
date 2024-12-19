view: fact_wiki_page_views {
  sql_table_name:
   -- if dev -- dev_analytics.deel_wiki.fact_wiki_page_views
   -- if prod -- analytics.deel_wiki.fact_wiki_page_views
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'This model is the mart layer for wiki users page views aggregated details.';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: page_view_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.page_view_id ;;
    description: "Table Primary Key"
  }

  dimension: page_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_id ;;
    description: "Page ID link to pages tables"
  }

  dimension: page_title {
    hidden: yes
    type: string
    sql: ${fact_wiki_pages.page_title} ;;
    description: "The title of the page associated with this maintenance ticket."
  }

  dimension: user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.user_id ;;
    description: "User ID link to users table"
  }

  dimension: page_viewer_name {
    label: "Viewer Name"
    group_label: "1 - Views Details"
    type: string
    sql: ${TABLE}.page_viewer_name ;;
    description: "User Name"
  }

  dimension: total_user_page_views_in_admin {
    hidden: yes
    label: "Total User views in Admin"
    type: number
    sql: ${TABLE}.total_user_page_views_in_admin ;;
    description: "Total aggregated page views in admin for the user"
  }

  dimension: total_user_page_views_in_extension {
    hidden: yes
    label: "Total User views in Extension"
    type: number
    sql: ${TABLE}.total_user_page_views_in_extension ;;
    description: "Total aggregated page views in browser extension for the user"
  }

  dimension: total_user_page_views_in_wiki {
    hidden: yes
    label: "Total User views in Wiki"
    type: number
    sql: ${TABLE}.total_user_page_views_in_wiki ;;
    description: "Total aggregated page views in wiki for the user"
  }

  dimension_group: last_viewed_by_user_at {
    label: "Last Viewed by User"
    group_label: "2 - Last Viewed by User At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_viewed_by_user_at ;;
    description: "User page last time view timestamp"
  }

#}

}

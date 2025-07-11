view: fact_wiki_page_views_daily {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_wiki.fact_wiki_page_views_daily
   -- if prod -- analytics.deel_wiki.fact_wiki_page_views_daily
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARCO_MONG' ;;
## Created date:07/10/25;;
## Updated date:07/10/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
  }

  dimension_group: reporting_date {
    label: "Reporting" 
    group_label: "1 - Reporting Details"       
    type: time
    timeframes: [      
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "The date of reporting."
  }

  dimension: page_id {
    type: number
    group_label: "2 - Page Details"
    sql: ${TABLE}.page_id ;;
    description: "ID of the Wiki page."
  }

  dimension: event_source {
    type: string
    group_label: "2 - Page Details"
    sql: ${TABLE}.event_source ;;
    description: "Origin of the page event e.g. wiki, admin or extension."
  }

  dimension: page_title {
    type: string
    group_label: "2 - Page Details"
    sql: ${TABLE}.page_title ;;
    description: "Page title"
  }

  dimension: page_description {
    type: string
    group_label: "2 - Page Details"
    sql: ${TABLE}.page_description ;;
    description: "Page description"
  }

  dimension: page_path {
    type: string
    group_label: "2 - Page Details"
    sql: ${TABLE}.page_path ;;
    description: ""
  }

  dimension: page_view_count {
    type: number
    group_label: "3 - Page Views Details"
    sql: ${TABLE}.page_view_count ;;
    description: "The number of page views for a specific page, date, and event source."
  }

  dimension: is_page_published {
    type: yesno
    group_label: "2 - Page Details"
    sql: ${TABLE}.is_page_published ;;
    description: "True if page is published"
  }

  dimension: is_page_deleted {
    type: yesno
    group_label: "2 - Page Details"
    sql: ${TABLE}.is_page_deleted ;;
    description: "True if page is deleted"
  }

  dimension: is_page_private {
    type: yesno
    group_label: "2 - Page Details"
    sql: ${TABLE}.is_page_private ;;
    description: "True if page is private"
  }

#}

}

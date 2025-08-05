view: fact_knowledge_page_views_daily {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_wiki.fact_knowledge_page_views_daily
   -- if prod -- analytics.deel_wiki.fact_knowledge_page_views_daily
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARCO_MONG' ;;
## Created date:08/04/25;;
## Updated date:08/04/25;;
## Description:'This base view provides daily aggregated page view metrics for knowledge pages, including metadata such as page details, origin, channel, and country, to support analytics and reporting on wiki and Knowledge Hub usage.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    hidden: yes
    primary_key: yes
    description: "Surrogate key with unique combination of fields"
  }

  dimension_group: reporting {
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
    sql: ${TABLE}.page_id ;;
    description: "The numeric ID of the page, if available (usually for articles)."
  }

  dimension: page_title {
    type: string
    sql: ${TABLE}.page_title ;;
    description: "Page title"
  }

  dimension: page_path {
    type: string
    sql: ${TABLE}.page_path ;;
    description: "The normalized relative URL of the page, without a leading slash."
  }

  dimension: page_description {
    type: string
    sql: ${TABLE}.page_description ;;
    description: "Page description"
  }

  dimension: origin {
    type: string
    sql: ${TABLE}.origin ;;
    description: "Indicates the source system of the page: 'internal' for wiki or 'external' for Knowledge Hub."
  }

  dimension: channel {
    type: string
    sql: ${TABLE}.channel ;;
    description: "The event source for internal pages or 'knowledge_hub' for external (client facing) pages."
  }

  dimension: page_type {
    type: string
    sql: ${TABLE}.page_type ;;
    description: "The category of the page, such as 'article', 'country', 'main', or 'internal'."
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "The extracted country name from the page path, if the page type is 'country'."
  }

  dimension: page_view_count {
    type: number
    sql: ${TABLE}.page_view_count ;;
    description: "The number of page views for a specific page, and date."
  }

#}

}

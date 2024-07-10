view: fact_wiki_pages {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_wiki.fact_wiki_pages
   -- if prod -- analytics.dbt_deel_wiki.fact_wiki_pages
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'This model is the mart layer for wiki page details.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: page_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.page_id ;;
    description: "Table Primary Key"
  }

  dimension: page_creator_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_creator_id ;;
    description: "User who created the page"
  }

  dimension: page_owner_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_owner_id ;;
    description: "User who owns the page"
  }

  dimension: page_author_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_author_id ;;
    description: "User who is indicated as the author of the page"
  }

  dimension: page_owner_group_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_owner_group_id ;;
    description: "User group who owns the page"
  }

  dimension: page_deleted_by_user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_deleted_by_user_id ;;
    description: "User who deleted the page"
  }

  dimension: page_hash {
    label: "Hash"
    type: string
    sql: ${TABLE}.page_hash ;;
    description: ""
  }

  dimension: page_title {
    label: "Title"
    type: string
    sql: ${TABLE}.page_title ;;
    description: "Page title"
  }

  dimension: page_description {
    label: "Description"
    type: string
    sql: ${TABLE}.page_description ;;
    description: "Page description"
  }

  dimension: page_content_type {
    label: "Content Type"
    type: string
    sql: ${TABLE}.page_content_type ;;
    description: "Page content Type (i.e: html, markdown, etc)"
  }

  dimension: owner_group_name {
    label: "Owner Group Name"
    type: string
    sql: ${TABLE}.owner_group_name ;;
    description: "Group name"
  }

  dimension: owner_name {
    label: "Owner Name"
    type: string
    sql: ${TABLE}.owner_name ;;
    description: "User Name   "
  }

  dimension: creator_name {
    label: "Creator Name"
    type: string
    sql: ${TABLE}.creator_name ;;
    description: "User Name  "
  }

  dimension: author_name {
    label: "Author Name"
    type: string
    sql: ${TABLE}.author_name ;;
    description: "User Name  "
  }

  dimension: deleted_by_name {
    label: "Deleted by Name"
    type: string
    sql: ${TABLE}.deleted_by_name ;;
    description: "User Name"
  }

  dimension: page_path {
    label: "Path"
    type: string
    sql: ${TABLE}.page_path ;;
    description: "Page html path"
  }

  dimension: tags_list {
    label: "Tags List"
    group_label: "Tags"
    type: string
    sql: ${TABLE}.tags_list ;;
    description: "List containing all tags inserted into a wiki page"
  }

 #dimension: total_page_views {
 #  label: "Total Page Views"
 #  hidden: yes
 #  type: number
 #  sql: ${TABLE}.total_page_views ;;
 #  description: "Total aggregated page views"
 #}

  dimension: is_page_published {
    label: "Is Published?"
    type: yesno
    sql: ${TABLE}.is_page_published ;;
    description: "True if page is published"
  }

  dimension: is_page_private {
    label: "Is Private?"
    type: yesno
    sql: ${TABLE}.is_page_private ;;
    description: "True if page is private"
  }

  dimension: is_page_scraping_prevented {
    label: "Is Scraing Prevented?"
    type: yesno
    sql: ${TABLE}.is_page_scraping_prevented ;;
    description: "True if scraping is forbidden"
  }

  dimension_group: page_updated_at {
    label: "Updated"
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
    sql: ${TABLE}.page_updated_at ;;
    description: "Page update timestamp"
  }

  dimension_group: page_publish_start_date {
    label: "Publish Start"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.page_publish_start_date ;;
    description: "Page publish start date timestamp"
  }

  dimension_group: page_publish_end_date {
    label: "Publish End"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.page_publish_end_date ;;
    description: "Page publish end date timestamp"
  }

  dimension_group: page_created_at {
    label: "Created"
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
    sql: ${TABLE}.page_created_at ;;
    description: "Page creation timestamp"
  }

  dimension_group: page_deleted_at {
    label: "Deleted"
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
    sql: ${TABLE}.page_deleted_at ;;
    description: "Page deleted timestamp"
  }

#}

}

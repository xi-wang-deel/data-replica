view: fact_wiki_pages {
  sql_table_name:
   -- if dev -- dev_analytics.deel_wiki.fact_wiki_pages
   -- if prod -- analytics.deel_wiki.fact_wiki_pages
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
    group_label: "1 - Page Details"
    type: string
    sql: ${TABLE}.page_hash ;;
    description: ""
  }

  dimension: page_title {
    label: "Title"
    group_label: "1 - Page Details"
    type: string
    sql: ${TABLE}.page_title ;;
    description: "Page title"
  }

  dimension: page_description {
    label: "Description"
    group_label: "1 - Page Details"
    type: string
    sql: ${TABLE}.page_description ;;
    description: "Page description"
  }

  dimension: page_content_type {
    label: "Content Type"
    group_label: "1 - Page Details"
    type: string
    sql: ${TABLE}.page_content_type ;;
    description: "Page content Type (i.e: html, markdown, etc)"
  }

  dimension: owner_group_name {
    label: "Owner Group Name"
    group_label: "3 - Owner Details"
    type: string
    sql: ${TABLE}.owner_group_name ;;
    description: "Group name"
  }

  dimension: owner_name {
    label: "Owner Name"
    group_label: "3 - Owner Details"
    type: string
    sql: ${TABLE}.owner_name ;;
    description: "User Name   "
  }

  dimension: creator_name {
    label: "Creator Name"
    group_label: "4 - Creator Details"
    type: string
    sql: ${TABLE}.creator_name ;;
    description: "User Name  "
  }

  dimension: author_name {
    label: "Author Name"
    group_label: "5 - Author Details"
    type: string
    sql: ${TABLE}.author_name ;;
    description: "User Name  "
  }

  dimension: deleted_by_name {
    label: "Deleted by Name"
    group_label: "1 - Page Details"
    type: string
    sql: ${TABLE}.deleted_by_name ;;
    description: "User Name"
  }

  dimension: page_path {
    label: "Path"
    group_label: "1 - Page Details"
    group_item_label: "1.1 Folder Path"
    type: string
    sql: ${TABLE}.page_path ;;
    description: "Page html path"
  }

  dimension: root_folder {
    label: "Root Folder"
    group_label: "1 - Page Details"
    group_item_label: "1.2 Root Folder"
    type: string
    sql: ${TABLE}.root_folder ;;
    description: "Root folder of the page path"
  }

  dimension: main_folder {
    label: "Main Folder"
    group_label: "1 - Page Details"
    group_item_label: "1.3 Main Folder"
    type: string
    sql: ${TABLE}.main_folder ;;
    description: "Main folder within the root folder of the page path"
  }

  dimension: sub_folder {
    label: "Sub Folder"
    group_label: "1 - Page Details"
    group_item_label: "1.4 Sub Folder"
    type: string
    sql: ${TABLE}.sub_folder ;;
    description: "Sub folder within the main folder of the page path"
  }

  dimension: tags_list {
    label: "Tags List"
    group_label: "6 - Tags"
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

  dimension: days_until_next_maintenance_cycle {
    group_label: "8 - Maintenance Cycles"
    type: number
    sql: ${TABLE}.days_until_next_maintenance_cycle ;;
    description: "The number of days remaining until the next scheduled maintenance cycle, based on the `next_maintenance_cycle_date`."
  }

  dimension: is_page_published {
    label: "Is Published?"
    group_label: "1 - Page Details"
    type: yesno
    sql: ${TABLE}.is_page_published ;;
    description: "True if page is published"
  }

  dimension: is_page_private {
    label: "Is Private?"
    group_label: "1 - Page Details"
    type: yesno
    sql: ${TABLE}.is_page_private ;;
    description: "True if page is private"
  }

  dimension: is_page_scraping_prevented {
    label: "Is Scraing Prevented?"
    group_label: "1 - Page Details"
    type: yesno
    sql: ${TABLE}.is_page_scraping_prevented ;;
    description: "True if scraping is forbidden"
  }

  dimension: current_maintenance_cycle_date {
    group_label: "8 - Maintenance Cycles"
    type: date
    sql: ${TABLE}.current_maintenance_cycle_date ;;
    description: "The creation date of the current maintenance ticket for the page."
  }

  dimension: previous_maintenance_cycle_date {
    group_label: "8 - Maintenance Cycles"
    type: date
    sql: ${TABLE}.previous_maintenance_cycle_date ;;
    description: "The creation date of the previous maintenance ticket for the page."
  }

  dimension: next_maintenance_cycle_date {
    group_label: "8 - Maintenance Cycles"
    type: date
    sql: ${TABLE}.next_maintenance_cycle_date ;;
    description: "The calculated scheduled date for the next maintenance cycle."
  }

  dimension_group: page_updated_at {
    label: "Updated"
    group_label: "2 - Updated At Timeframes"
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
    group_label: "2 - Publish  Start At Timeframes"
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
    group_label: "2 - Publish End At Timeframes"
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
    group_label: "2 - Created At Timeframes"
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
    group_label: "2 - Deleted At Timeframes"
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

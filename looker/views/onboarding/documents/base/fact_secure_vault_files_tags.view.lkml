view: fact_secure_vault_files_tags {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_secure_vault_files_tags
   -- if prod -- analytics.onboarding.fact_secure_vault_files_tags
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:05/15/25;;
## Updated date:05/15/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique Id for the record"
  }

  dimension: document_tag_id {
    type: string
    sql: ${TABLE}.document_tag_id ;;
    description: "Unique ID for the record"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique ID for the organization that created the tag"
  }

  dimension: file_id {
    type: number
    sql: ${TABLE}.file_id ;;
    description: "unique id of the uploaded file"
  }

  dimension: document_tag_name {
    type: string
    sql: ${TABLE}.document_tag_name ;;
    description: "Record Name"
  }

  dimension: document_tag_description {
    type: string
    sql: ${TABLE}.document_tag_description ;;
    description: "Record Description"
  }

  dimension_group: document_tag_added_at {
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
    sql: ${TABLE}.document_tag_added_at ;;
    description: "Timestamp of record creation"
  }

  dimension_group: document_tag_created_at {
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
    sql: ${TABLE}.document_tag_created_at ;;
    description: "Timestamp of record creation"
  }

#}

}

view: dim_deel_engage_attachments {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_attachments
   -- if prod -- analytics.engage.dim_deel_engage_attachments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/06/24;;
## Updated date:12/06/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: attachment_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.attachment_id ;;
    description: "Attacment ID"
  }

  dimension: attachable_id {
    type: string
    sql: ${TABLE}.attachable_id ;;
    description: "Attachble ID"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "Deel user that created  the attachment"
  }

  dimension: attachment_type_slug {
    type: string
    sql: ${TABLE}.attachment_type_slug ;;
    description: "Attachment Slug type"
  }

  dimension: file_name {
    type: string
    sql: ${TABLE}.file_name ;;
    description: "The name of the file"
  }

  dimension: file_content_type {
    type: string
    sql: ${TABLE}.file_content_type ;;
    description: "The type of content in the file"
  }

  dimension: file_key {
    type: string
    sql: ${TABLE}.file_key ;;
    description: "The file key"
  }

  dimension: attachable_type {
    type: string
    sql: ${TABLE}.attachable_type ;;
    description: "The type of attachment"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Attachment type created timestamp"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Attachment type updated timestamp"
  }

##################
#---MEASURES---#
##################

  measure: count_attachments {
    type: count_distinct
    sql: ${TABLE}.attachment_id ;;
    description: "Count of attachments"
  }

  measure: count_attachables {
    type: count_distinct
    sql: ${TABLE}.attachable_id ;;
    description: "Count of attachables"
  }
#}

}

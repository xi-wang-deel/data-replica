view: dim_comments {
  sql_table_name:
   -- if dev -- dev_analytics.extras.dim_comments
   -- if prod -- analytics.extras.dim_comments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Javi Gismero' ;;
## Created date:05/16/25;;
## Updated date:05/16/25;;
## Description:'Model that holds the comments from candidate feedback, job request briefings and business chats.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: comment_id {
    type: number
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.comment_id ;;
    description: "PK of the table"
  }

  dimension: candidate_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.candidate_id ;;
    description: "Reference to the Candidate entity"
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: org_vendor_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.org_vendor_id ;;
    description: "Reference to the Organization vendor entity"
  }

  dimension: vendor_requisition_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.vendor_requisition_id ;;
    description: "Reference to the Vendor Requisition entity"
  }

  dimension: created_by_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.created_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: updated_by_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.updated_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: sender_type {
    type: string
    group_label: "Comment Info"
    sql: ${TABLE}.sender_type ;;
    description: "Comment sender type"
  }

  dimension: type {
    type: string
    group_label: "Comment Info"
    sql: ${TABLE}.type ;;
    description: "Type of comment"
  }

  dimension: comment {
    type: string
    group_label: "Comment Info"
    sql: ${TABLE}.comment ;;
    description: "Comment text"
  }

  dimension_group: created_at {
    type: time
    group_label: "Comment Info"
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
    description: "Timetsamp when comment was created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Comment Info"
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
    description: "Timetsamp when the comment was updated"
  }

#}

}

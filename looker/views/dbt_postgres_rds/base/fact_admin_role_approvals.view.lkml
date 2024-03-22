view: fact_admin_role_approvals {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_admin_role_approvals
    -- if prod -- analytics.dbt_postgres_rds.fact_admin_role_approvals
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:10/18/23;;
## Updated date:10/18/23;;
## Description:'Data Owner: Penko Atanaschev, Platform Vertical, Internal Tools team
#
# Slack Channel ID: C034Z0KT8BB
#
# DEV Owner: Internal tools team - Konstantin Mikhaliukovich
#
# This model represents gets all the approvals for requests for access for our Admin tool.
# Each row is a new approval. This table is linked to the admin_role_requests table.\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: admin_role_approval_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.admin_role_approval_id ;;
    description: "Id of the approval for Admin access."
  }

  dimension: approver_id {
    type: number
    sql: ${TABLE}.approver_id ;;
    description: "The user id of the person who has to approve the request. There might be multiple approvers for the same request"
  }

  dimension: admin_role_request_id {
    type: number
    sql: ${TABLE}.admin_role_request_id ;;
    description: "The id of the request_id. This field is used to join to admin_role_requests"
  }

  dimension_group: approved_at {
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
    sql: ${TABLE}.approved_at ;;
    description: "The date at which the request for this specific approver was approved"
  }

  dimension_group: rejected_at {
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
    sql: ${TABLE}.rejected_at ;;
    description: "The date at which the request for this specific approver was rejected"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

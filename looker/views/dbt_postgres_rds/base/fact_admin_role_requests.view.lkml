view: fact_admin_role_requests {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_admin_role_requests
    -- if prod -- analytics.dbt_postgres_rds.fact_admin_role_requests
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:10/18/23;;
## Updated date:10/18/23;;
## Description:'Data Owner: Penko Atanaschev, Product analyst
# Slack Channel ID: C034Z0KT8BB
#
# Dev Owner: Internal tools team - Konstantin Mikhaliukovich
#
# This model represents gets all the requests for access for our Admin tool.
# Each row is a new request.
# Moving forward anyone who wants access to Admin will follow the access flow in Slack, which will create a new request here.\n';;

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

  dimension: admin_role_request_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.admin_role_request_id ;;
    description: "Id of the Admin role access request for the admin tool"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "The user id of the user who is supposed to get the approval"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the request - was it approved, rejected, pending,etc"
  }

  dimension_group: expiration_date {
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
    sql: ${TABLE}.expiration_date ;;
    description: "When this request will expire"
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
    description: "When the record was created"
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
    description: "When the record was updated"
  }

  dimension_group: approved_or_rejected_last_timestamp {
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
    sql: ${TABLE}.approved_or_rejected_last_timestamp ;;
    description: "When the record was updated"
  }

  dimension: time_spent_on_approval_or_rejection {
    type: number
    sql: ${TABLE}.time_spent_on_approval_or_rejection ;;
    description: "When the record was updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: total_requests {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

view: fact_payout_request_changelogs {
  label: "fact_payout_request_changelogs"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_payout_request_changelogs
   -- if prod -- analytics.dbt_payroll.fact_payout_request_changelogs
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 07/17/24;;
## Updated date:07/17/24;;
## Description: View model with the change log of all payout requests, including excluded ones;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      fact_payout_requests.payout_package_id,
      fact_payout_requests.payroll_event_id,
      fact_payout_requests.contract_oid,
      fact_payout_requests.informational_status,
      fact_payout_requests.amount,
      fact_payout_packages.payout_type
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payout_request_changelogs_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.payout_request_changelogs_id ;;
    group_label: "IDs"
    description: "PK. Identifies the payout request changelog"
  }

  dimension: payout_request_id {
    type: string
    sql: ${TABLE}.payout_request_id ;;
    group_label: "IDs"
    description: "Reference to payout request ID"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    group_label: "IDs"
    description: "The id associated with a user's account which can contain more than a user profile id
                  associated with it. This is only used in the back-end of the app"
  }

  dimension: action {
    type: string
    sql: ${TABLE}.action ;;
    group_label: "Change Log Information"
    description: "Action done by user ID in the payout request"
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    group_label: "User Data"
    description: "Email for the action's user"
  }

  dimension: is_prm {
    type: yesno
    sql: ${TABLE}.is_prm ;;
    group_label: "User Data"
    description: "Identify if the action's user is a PRM or CFM"
  }

  dimension: is_cfm {
    type: yesno
    sql: ${TABLE}.is_cfm ;;
    group_label: "User Data"
    description: "Identify if the action's user is a PRM or CFM"
  }

  dimension_group: payout_request_action_created {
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
    sql: ${TABLE}.payout_request_action_created_at ;;
    description: "Date when the payout changelog was created"
  }

  dimension_group: payout_request_action_deleted {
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
    sql: ${TABLE}.payout_request_action_deleted_at ;;
    description: "Date when the payout changelog was deleted"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_payout_request {
    type: count_distinct
    description: "Count of payout requests"
    sql: ${payout_request_id} ;;
    drill_fields: [detail*]
  }


#}

}

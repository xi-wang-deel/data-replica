view: fact_deel_engage_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.engage.fact_deel_engage_assignments
   -- if prod -- analytics.engage.fact_deel_engage_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      assignment_id,
      assignment_type,
      hris_organization_user_id,
      created_at_date,
      updated_at_date,
      dim_deel_engage_companies.organization_id,
      dim_deel_engage_companies.company_name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique key"
  }

  dimension: assignment_id {
    type: string
    sql: ${TABLE}.assignment_id ;;
    description: "Unique identifier for the assignment"
  }

  dimension: assignable_id {
    type: string
    sql: ${TABLE}.assignable_id ;;
    description: "Unique identifier for the assignable item"
  }

  dimension: supplementary_assignment_id {
    type: string
    sql: ${TABLE}.supplementary_assignment_id ;;
    description: "ID is linked to career role card level id and review feedback cycle company user id. Filter on assignment type"
  }

  dimension: hris_organization_user_id {
    type: string
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "HRIS organization ID of the user"
  }

  dimension: assignee_name {
    type: string
    sql: ${TABLE}.assignee_name ;;
    description: "Assignee full name"
  }

  dimension: assignee_email {
    type: string
    sql: ${TABLE}.assignee_email ;;
    description: "Assignee email address."
  }

  dimension: assigned_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.assigned_by_hris_organization_user_id ;;
    description: "ID of the HRIS organization user who assigned the task."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: assignment_type {
    type: string
    sql: ${TABLE}.assignment_type ;;
    description: "The type of the product used"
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
    description: "Timestamp when the assignment record was created"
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
    description: "Timestamp when the assignment record was last updated"
  }

  dimension_group: assigned {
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
    sql: ${TABLE}.assigned_at ;;
    description: "Timestamp when the assignment was assigned"
  }

  dimension_group: started {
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
    sql: ${TABLE}.started_at ;;
    description: "Timestamp when the assignment record was created"
  }

  dimension_group: completed {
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
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp for assignment completion"
  }

  dimension: issued_certificates {
    type: string
    sql: ${TABLE}.issued_certificates ;;
    description: "Title of the certificate issued by completing the assignment"
  }


#}


##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}

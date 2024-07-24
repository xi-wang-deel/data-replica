view: dim_entity_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_ops.dim_entity_assignments
   -- if prod -- analytics.dbt_ops.dim_entity_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:07/24/24;;
## Updated date:07/24/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: entity_assignment_id {
    type: number
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.entity_assignment_id ;;
    description: "Unique key of the model"
  }

  dimension: legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "Unique ID of the legal entity that is linked to the assignment"
  }

  dimension: admin_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.admin_profile_id ;;
    description: "Unique identifier of admin profile that is assigned to the entity"
  }

  dimension: assigned_user_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.assigned_user_id ;;
    description: "Unique identifier of the Deel user linked to the assigned profile."
  }

  dimension: assigned_email {
    type: string
    group_label: "Assigned Profile info"
    sql: ${TABLE}.assigned_email ;;
    description: "Work email address of the assigned profile."
  }

  dimension: assigned_full_name {
    type: string
    group_label: "Assigned Profile info"
    sql: ${TABLE}.assigned_full_name ;;
    description: "Full name of the assigned profile."
  }

  dimension: entity_assignment_type {
    type: string
    sql: ${TABLE}.entity_assignment_type ;;
    description: "Type of entity assignment; GP or EOR."
  }

  dimension: assigned_role {
    type: string
    sql: ${TABLE}.assigned_role ;;
    description: "Name of the assignment. At the moment entity assignment is only relevant for PRMs or PIMs"
  }

  dimension: entity_country_code {
    type: string
    group_label: "Entity info"
    sql: ${TABLE}.entity_country_code ;;
    description: "Two letter code of the country of the entity linked to the assignment"
  }

  dimension: entity_name {
    type: string
    group_label: "Entity info"
    sql: ${TABLE}.entity_name ;;
    description: "Name of the entity linked to the assignment"
  }

  dimension: is_assigned_profile_active {
    type: yesno
    group_label: "Assigned Profile info"
    sql: ${TABLE}.is_assigned_profile_active ;;
    description: "Indicates if the assigned profile is currently active."
  }

  dimension: is_assigned_country_payroll_role {
    type: yesno
    sql: ${TABLE}.is_assigned_country_payroll_role ;;
    description: "Indicates if the assigned profile has a corresponding assignment in the country level assignment table."
  }

  dimension_group: entity_assignment_created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
    ]
    sql: ${TABLE}.entity_assignment_created_at ;;
    description: "Timestamp when the entity assignment was created"
  }

  dimension_group: entity_assignment_updated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
    ]
    sql: ${TABLE}.entity_assignment_updated_at ;;
    description: "Timestamp when the entity assignment was updated"
  }

#}

}

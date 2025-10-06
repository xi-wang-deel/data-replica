view: dim_entity_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.ops.dim_entity_assignments
   -- if prod -- analytics.ops.dim_entity_assignments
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

  dimension: assignment_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.assignment_id ;;
    description: "Unique ID of the assignment"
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
    group_label: "Entity info"
    label: "Entity Type"
    type: string
    sql: ${TABLE}.entity_assignment_type ;;
    description: "Type of entity assignment; GP or EOR."
  }

  dimension: assigned_role {
    type: string
    group_label: "Assigned Role"
    sql: ${TABLE}.assigned_role ;;
    description: "Name of the assignment. At the moment entity assignment is only relevant for PRM, PTL"
  }

  dimension: assigned_role_category {
    type: string
    group_label: "Assigned Role"
    sql: ${TABLE}.assigned_role_category ;;
    description: "Category of the assignments. At the moment, entity assignment is only relevant for Payroll"
  }

  dimension: assigned_role_team {
    group_label: "Assigned Role"
    type: string
    sql: ${TABLE}.assigned_role_team ;;
    description: "Name of the admin team for the assignment;
    Mobility
    Customer Support
    Payroll Ops
    Legal
    Treasury
    Fintech
    HRX
    Payroll Compliance
    Finance - CFM
    Payroll Implementation."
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

  dimension: active_contracts {
    type: number
    group_label: "Contract counts"
    sql: ${TABLE}.active_contracts ;;
    description: "Number of active contracts linked to this Payroll entity."
  }

  dimension: active_or_onboarding_contracts {
    type: number
    group_label: "Contract counts"
    sql: ${TABLE}.active_or_onboarding_contracts ;;
    description: "Number of active or onboarding contracts linked to this Payroll entity (status is in_progress, onboarding, onboarded)"
  }

  dimension: is_assigned_profile_active {
    type: yesno
    group_label: "Assigned Profile info"
    sql: ${TABLE}.is_assigned_profile_active ;;
    description: "Indicates if the assigned profile is currently active."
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

view: dim_entity_role_requirements {
  sql_table_name:
   -- if dev -- dev_analytics.ops.dim_entity_role_requirements
   -- if prod -- analytics.ops.dim_entity_role_requirements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:11/14/24;;
## Updated date:11/14/24;;
## Description:'';;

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
    description: "Unique key of the model; formed from assignment_id and payroll_legal_entity_id"
  }

  dimension: assignment_id {
    hidden: yes
    type: number
    sql: ${TABLE}.assignment_id ;;
    description: "Unique ID of the type of role the profile is assigned to. Links to admin_team_assignment_definitions."
  }

  dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Unique ID of the legal entity that is linked to the assignment"
  }

  dimension: assignment_name {
    type: string
    sql: ${TABLE}.assignment_name ;;
    description: "Name of the assignment. At the moment entity assignment is only relevant for PRMs or Payroll Team Leader"
  }

  dimension: assignment_team {
    type: string
    sql: ${TABLE}.assignment_team ;;
    description: "Name of the admin team;
    Mobility
    Customer Support
    Payroll Ops
    Legal
    Treasury
    Fintech
    HRX
    Payroll Compliance
    Finance - CFM
    Payroll Implementation"
  }

  dimension: assignment_type {
    label: "Payroll Entity Type"
    type: string
    sql: ${TABLE}.assignment_type ;;
    description: "Type of entity assignment; GP or EOR."
  }

  dimension: is_required {
    group_label: "Requirement Flags"
    type: yesno
    sql: ${TABLE}.is_required ;;
    description: "Boolean to indicate if this particular role on EOR/GP contracts is required."
  }

#}

}

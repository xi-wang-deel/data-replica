view: dim_country_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.ops.dim_country_assignments
   -- if prod -- analytics.ops.dim_country_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:07/16/24;;
## Updated date:07/16/24;;
## Description:'Marts model for country level assignments; one row per assigned profile x role x country.
##              This model enriches the intermediate layer by adding details about the assigned profile, as well as the number of active contracts in a country.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: country_assignment_id {
    type: number
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.country_assignment_id ;;
    description: "Unique key of the model."
  }

  dimension: assignment_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.assignment_id ;;
    description: "Unique ID of the type of role the profile is assigned to. Links to admin_team_assignment_definitions."
  }

  dimension: admin_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.admin_profile_id ;;
    description: "Unique identifier of admin profile that is assigned to the country/role"
  }

  dimension: admin_team_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.admin_team_id ;;
    description: "Unique ID of the team, linked to stg_deel_public__teams"
  }

  dimension: assigned_user_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.assigned_user_id ;;
    description: "Unique identifier of the Deel user linked to the assigned profile."
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Two letter code of the country linked to the assignment."
  }

  dimension: assigned_role {
    group_label: "Assigned Role"
    type: string
    sql: ${TABLE}.assigned_role ;;
    description: "Name of the assignment eg Payroll Regional Lead, Legal - MSA, Mobility Regional Lead"
  }

  dimension: assigned_role_category {
    group_label: "Assigned Role"
    type: string
    sql: ${TABLE}.assigned_role_category ;;
    description: "Inferred category of the assignment. Uses a custom mapping on the assignment name to determine the category.
    Options are; payroll, finance, mobility, hrx, legal, treasury, customer_support, fintech.
    These should align with the categories in Admin UI."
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

  dimension: gp_active_contracts {
    type: number
    group_label: "Active Contract counts"
    sql: ${TABLE}.gp_active_contracts ;;
    description: "Number of active GP contracts in this country.
    Uses contract_type_main = 'gp' and 'employment country' from int_contracts."
  }

  dimension: eor_active_contracts {
    type: number
    group_label: "Active Contract counts"
    sql: ${TABLE}.eor_active_contracts ;;
    description: "Number of active EOR contracts in this country.
    Uses contract_type_main = 'eor' and 'employment country' from int_contracts."
  }

  dimension: ic_active_contracts {
    type: number
    group_label: "Active Contract counts"
    sql: ${TABLE}.ic_active_contracts ;;
    description: "Number of active IC contracts in this country.
    Uses contract_type_main = 'ic' and 'employment country' from int_contracts."
  }

  dimension: peo_active_contracts {
    type: number
    group_label: "Active Contract counts"
    sql: ${TABLE}.peo_active_contracts ;;
    description: "Number of active PEO contracts in this country.
    Uses contract_type_main = 'peo' and 'employment country' from int_contracts."
  }

  dimension: is_assignment_required {
    type: yesno
    sql: ${TABLE}.is_assignment_required ;;
    description: "Indicates whether the assignment is required"
  }

  dimension: is_assigned_profile_active {
    type: yesno
    group_label: "Assigned Profile info"
    sql: ${TABLE}.is_assigned_profile_active ;;
    description: "Indicates if the assigned profile has a corresponding assignment in the country level assignment table."
  }

  dimension_group: country_assignment_created_at {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.country_assignment_created_at ;;
    description: "Timestamp when the country assignment was created"
  }

  dimension_group: country_assignment_updated_at {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.country_assignment_updated_at ;;
    description: "Timestamp when the country assignment was updated"
  }

#}

}

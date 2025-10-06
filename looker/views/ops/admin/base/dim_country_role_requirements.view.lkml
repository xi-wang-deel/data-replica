view: dim_country_role_requirements {
  sql_table_name:
   -- if dev -- dev_analytics.ops.dim_country_role_requirements
   -- if prod -- analytics.ops.dim_country_role_requirements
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
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of this model; formed from the country code and assignment_id"
  }

  dimension: assignment_id {
    hidden: yes
    type: number
    sql: ${TABLE}.assignment_id ;;
    description: "Unique ID of the type of role the profile is assigned to. Links to admin_team_assignment_definitions."
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "USE THIS FIELD TO SEE ALL POSSIBLE COUNTRIES. Two letter code of the country linked to the assignment."
  }

  dimension: assignment_name {
    group_label: "ALL ROLES"
    type: string
    sql: ${TABLE}.assignment_name ;;
    description: "USE THIS FIELD TO SEE ALL POSSIBLE ROLES. Name of the assignment eg Payroll Regional Lead, Legal - MSA, Mobility Regional Lead"
  }

  dimension: assignment_team {
    group_label: "ALL ROLES"
    type: string
    sql: ${TABLE}.assignment_team ;;
    description: "USE THIS FIELD TO SEE ALL POSSIBLE TEAMS. Name of the admin team;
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
    hidden: yes
    type: string
    sql: ${TABLE}.assignment_type ;;
    description: "Type of assignments; at the moment this is just 'country'"
  }

  dimension: is_required {
    group_label: "Requirement Flags"
    label: "Is Required for Country?"
    type: yesno
    sql: ${TABLE}.is_required ;;
    description: "Indicates whether the assignment is required for country assignments. This means there must be a profile assigned to this role on each country."
  }

  dimension: peo_active_contracts {
    type: number
    group_label: "Active Contract counts"
    sql: ${TABLE}.peo_active_contracts ;;
    description: "Number of active PEO contracts in this country.
    Uses contract_type_main = 'peo' and 'employment country' from int_contracts."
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

#}

}

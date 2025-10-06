view: rpt_prm_capacity_by_month {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_prm_capacity_by_month
   -- if prod -- analytics.rpt_payroll.rpt_prm_capacity_by_month
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:03/27/2025;;
## Updated date:03/28/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary Key"
  }

  dimension: month_date {
    type: date
    sql: ${TABLE}.month_date ;;
    description: "The month of the activity"
  }

  dimension: admin_profile_id {
    type: number
    sql: ${TABLE}.admin_profile_id ;;
    description: "Unique identifier of admin profile that is assigned to the country/role"
  }

  dimension: assigned_email {
    type: string
    sql: ${TABLE}.assigned_email ;;
    description: "Deel email of the admin profile"
  }

  dimension: assigned_full_name {
    type: string
    sql: ${TABLE}.assigned_full_name ;;
    description: "Full name of the admin profile"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: count_entities {
    type: number
    sql: ${TABLE}.count_entities ;;
    description: "Count the total entities the PRM is assigned to"
  }

  dimension: total_contracts_per_prm_ {
    type: number
    sql: ${TABLE}.total_contracts_per_prm ;;
    description: "Count the total contracts per PRM by month"
  }

  measure: total_contracts_per_prm {
    type: sum
    sql: ${TABLE}.total_contracts_per_prm ;;
    description: "Count the total contracts per PRM by month"
    drill_fields: [month_date, assigned_email, assigned_full_name, total_contracts_per_prm_ ]
  }

#}

}

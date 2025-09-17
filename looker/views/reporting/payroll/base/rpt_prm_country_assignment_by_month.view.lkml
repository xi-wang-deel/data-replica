view: rpt_prm_country_assignment_by_month {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_prm_country_assignment_by_month
   -- if prod -- analytics.rpt_payroll.rpt_prm_country_assignment_by_month
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:03/27/2025;;
## Updated date:03/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: month_of {
    type: date
    datatype: date
    sql: CAST(${TABLE}.month_of AS DATE) ;;
    description: "The month of the assignment"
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

  dimension: assigned_role {
    type: string
    sql: ${TABLE}.assigned_role ;;
    description: "The role of the assignee"
  }

  dimension: count_country_assigned {
    type: number
    sql: ${TABLE}.count_country_assigned ;;
    description: "Count the distinct countries that were assigned to the PRM"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "The country of the contract OID"
  }

  dimension: prm_capacity_per_country_ {
    type: number
    sql: ${TABLE}.prm_capacity_per_country ;;
    description: "The prm capacity per country. E.g, it's the ratio of 1:how many countries the PRM is working on"
  }

  measure: prm_capacity_per_country {
    type: sum
    sql: ${prm_capacity_per_country_} ;;
    description: "The prm capacity per country. E.g, it's the ratio of 1:how many countries the PRM is working on"
    value_format: "0.00"
    drill_fields: [month_of, assigned_full_name, assigned_email, prm_capacity_per_country_]
  }


#}

}

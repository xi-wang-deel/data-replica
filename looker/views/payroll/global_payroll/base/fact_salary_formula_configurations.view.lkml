view: fact_salary_formula_configurations {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_salary_formula_configurations
   -- if prod -- analytics.payroll.fact_salary_formula_configurations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Aleksandra Plentsova ;;
## Created date:01/09/2025;;
## Updated date:09/01/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: icp_id {
    type: number
    sql: ${TABLE}.icp_id ;;
    description: "Id of the icp"
  }

  dimension: icp_name {
    type: string
    sql: ${TABLE}.icp_name ;;
    description: "Name of the ICP"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country"
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "Experience type (EOR/GP/PEO)"
  }

  dimension: is_missing_g2n_salary_formula {
    type: string
    sql: ${TABLE}.is_missing_g2n_salary_formula ;;
    description: "Boolean flag if icp is missing g2n salary formula"
  }

  dimension: is_missing_cycle_salary {
    type: string
    sql: ${TABLE}.is_missing_cycle_salary ;;
    description: "Boolean flag if icp is missing g2n salary cycle formula"
  }

  dimension: is_missing_formulas {
    type: string
    sql: ${TABLE}.is_missing_formulas ;;
    description: "Boolean flag if icp is missing g2n salary formula or g2n salary cycle formula"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Formula status"
  }

#}

}

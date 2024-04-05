view: dim_master_country_teams {
  label: "dim_prm_cfm_countries"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_master_country_teams
    -- if prod -- analytics.dbt_payroll.dim_master_country_teams
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/01/2024;;
## Updated date:03/13/2024;;
## Description: 'Dim model with most updated data for countries assigned to PRMs, backup PRMs and CFMs';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Table PK. It is the concatenation of country code, manager type, deel work email and ingested date"
  }

  dimension: deel_profile_id {
    type: string
    sql: ${TABLE}.deel_profile_id ;;
    description: "Deel Profile ID"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2 letter country code. It is the country the PRM and CFM are assigned to"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Country name, string literal. It is the country the PRM and CFM are assigned to"
  }

  dimension: deel_work_email {
    type: string
    sql: ${TABLE}.deel_work_email ;;
    description: "PRM and CFMs deel e-mail"
  }

  dimension: manager_type {
    type: string
    sql: ${TABLE}.manager_type ;;
    description: "Identify if the deel employee is or it is working as PRM, PRM backup or CFM for the country"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Deel employee name"
  }

  dimension: is_employee_active_now {
    type: yesno
    sql: ${TABLE}.is_employee_active_now ;;
    description: "TRUE if the deel employee is active. To be active the employee should not have an end date record"
  }

  dimension: employee_start_date {
    type: date
    sql: ${TABLE}.employee_start_date ;;
    description: "Deel employee start date"
  }

  dimension: employee_end_date {
    type: date
    sql: ${TABLE}.employee_end_date ;;
    description: "Deel employee end date"
  }

  dimension: ingested_date {
    type: date
    sql: ${TABLE}.ingested_date ;;
    description: "date when the data is ingested from the Gsheets datasource"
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

view: dim_master_country_teams {
  label: "dim_master_country_teams"
  sql_table_name: dbt_payroll.dim_master_country_teams ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/01/2024;;
## Updated date:02/01/24;;
## Description:'';;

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
    description: "Table PK. It is the concatenation of country code, manager type and deel work email"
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

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region. It is the region the PRM and CFM are assigned to"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub-region. It is the sub-region the PRM and CFM are assigned to"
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

  dimension: is_active_now {
    type: yesno
    sql: ${TABLE}.is_active_now ;;
    description: "TRUE if the deel employee is active. To be active the employee should not have an end date record"
  }

  dimension: start_date {
    type: date
    sql: ${TABLE}.start_date ;;
    description: "Deel employee start date"
  }

  dimension: end_date {
    type: date
    sql: ${TABLE}.end_date ;;
    description: "Deel employee end date"
  }

  dimension_group: data_ingested {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.data_ingested_at ;;
    description: "Time when the data is ingested from the Gsheets datasource"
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

view: snowflake_database_storage_usage_daily {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.snowflake_database_storage_usage_daily
   -- if prod -- analytics.data_internal.snowflake_database_storage_usage_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      usage_date_date,
      account_name,
      database_name,
      group_database_name,
      is_pr_db,
      is_sandbox_db,
      average_database_gigabytes,
      average_failsafe_gigabytes,
      average_total_storage_gigabytes
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "A composed hashed unique key generated based on the following fields: usage_date, account_name, organization_name and database_id."
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: "The readable name of the Snowflake account to which the database belongs to."
  }

  dimension: database_name {
    type: string
    sql: ${TABLE}.database_name ;;
    description: "The Snowflake database name associated to the record's storage metric."
  }

  dimension_group: usage_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.usage_date ;;
    description: "The reference usage date, which represents the day of the Snowflake database storage state."
  }

  dimension: is_month_final_state {
    type: yesno
    sql: ${TABLE}.is_month_final_state ;;
    description: "A boolean flag that represents if the record is the month latest state snapshot."
  }

  dimension: is_sandbox_db {
    type: yesno
    sql: ${TABLE}.is_sandbox_db ;;
    description: "A boolean flag that indicates if the record refers to a SANDBOX database, this calculation is done checking if the database name has the prefix SAND_."
  }

  dimension: is_pr_db {
    type: yesno
    sql: ${TABLE}.is_pr_db ;;
    description: "A boolean flag that indicates if the record refers to a PR CI testing database, this calculation is done checking if the database name has the prefix PR."
  }

  dimension: group_database_name {
    type: string
    sql: ${TABLE}.group_database_name ;;
    description: "A calculated String which groups the databased by its general types, where databases that have is_pr_db equals to true are grouped as PR, while databases which have is_sandbox_db equals to true will be grouped as SANDBOX all the other databases will use its original database name."
  }

  dimension: average_database_gigabytes {
    type: string
    sql: ${TABLE}.average_database_gigabytes ;;
    description: "The size of the Database in gigabytes for the record's usage_date, every record represents the current size of the database for the given date."
  }

  dimension: average_failsafe_gigabytes {
    type: string
    sql: ${TABLE}.average_failsafe_gigabytes ;;
    description: "The size of the Database Failsafe in gigabytes for the record's usage_date, every record represents the current size of the database for the given date. Fail-safe is a data recovery service that is provided on a best effort basis and is intended only for use when all other recovery options have been attempted,  It is for use only by Snowflake to recover data that may have been lost or damaged due to extreme operational failures."
  }

  dimension: average_total_storage_gigabytes {
    type: string
    sql: ${TABLE}.average_total_storage_gigabytes ;;
    description: "A sum of average_database_gigabytes and average_failsafe_gigabytes."
  }

  dimension_group: deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deleted ;;
    description: "The data when the database was deleted from Snowflake, it's used because even a database is deleted we still might have failsafe data."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: sum_average_database_gigabytes {
    group_label: "Sum Total Database Gigabytes"
    hidden: no
    type: sum
    sql: ${TABLE}.average_database_gigabytes ;;
    description: "Sum total size of Database."
    drill_fields: [detail*]
  }

  measure: sum_average_failsafe_gigabytes {
    group_label: "Sum Total Database Failsafe Gigabytes"
    hidden: no
    type: sum
    sql: ${TABLE}.average_failsafe_gigabytes ;;
    description: "Sum total size of Database Failsafe data."
    drill_fields: [detail*]
  }

  measure: sum_average_total_storage_gigabytes {
    group_label: "Sum Total Database Total Gigabytes"
    hidden: no
    type: sum
    sql: ${TABLE}.average_total_storage_gigabytes ;;
    description: "Sum total size of Database data Including Failsafe and Common storage."
    drill_fields: [detail*]
  }

#}

}

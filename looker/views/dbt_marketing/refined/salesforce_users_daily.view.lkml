include: "/looker/views/dbt_marketing/base/salesforce_users.view.lkml"

view: salesforce_users_daily {
  extends: [salesforce_users]
  sql_table_name: "DBT_MARKETING"."SALESFORCE_USERS_DAILY" ;;


  dimension_group: partition {
    hidden: yes
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PARTITION_DATE" ;;
  }


  dimension: user_date_id {
    hidden: yes
    type: string
    sql: ${TABLE}."USER_DATE_ID" ;;
  }

}

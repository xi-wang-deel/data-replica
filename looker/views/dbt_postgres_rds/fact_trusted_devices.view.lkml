view: fact_user_devices {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_user_devices
    -- if prod -- analytics.dbt_postgres_rds.fact_user_devices
    ;;

  dimension: browser {
    type: string
    sql: ${TABLE}."BROWSER" ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: device {
    type: string
    sql: ${TABLE}."DEVICE" ;;
  }

  dimension: fingerprint {
    type: string
    sql: ${TABLE}."FINGERPRINT" ;;
  }

  dimension: ip {
    type: string
    sql: ${TABLE}."IP" ;;
  }

  dimension: latitude {
    type: number
    sql: ${TABLE}."LATITUDE" ;;
  }

  dimension_group: logged_out {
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
    sql: CAST(${TABLE}."LOGGED_OUT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: longitude {
    type: number
    sql: ${TABLE}."LONGITUDE" ;;
  }

  dimension_group: trusted {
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
    sql: CAST(${TABLE}."TRUSTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: device_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."USER_DEVICE_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: user_agent {
    type: string
    sql: ${TABLE}."USER_AGENT" ;;
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: is_trusted {
    description: "if the device has a trusted_at timestamp"
    type: yesno
    sql: ${trusted_date} IS NOT NULL;;
  }

##### MEASUREMENTS #####



  measure: distinct_count_users_with_trusted_devices {
    label: "Total Users with Trusted Devices"
    type: count_distinct
    sql:   ${TABLE}."USER_ID" ;;
    filters: [is_trusted: "Yes"]
    drill_fields: []
  }

  measure: count_trusted_devices {
    label: "Count Total Trusted Devices"
    type: count_distinct
    sql: ${TABLE}."USER_DEVICE_ID" ;;
    filters: [is_trusted: "Yes"]
    drill_fields: []
  }

  measure: avg_devices_per_user {
    label: "AVG Trusted Devices per user"
    type: number
    value_format: "0.00"
    sql: ${count_trusted_devices} / ${distinct_count_users_with_trusted_devices};;
    drill_fields: []
  }

  measure: users_with_no_trusted_device {
    label: "Users with Trusted Device out of Total Users %"
    type: number
    value_format: "0.000%"
    sql: ${distinct_count_users_with_trusted_devices} / ${dim_user.count} ;;
    drill_fields: []
  }

}

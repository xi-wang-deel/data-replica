view: fact_organization_whitelabel_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_organization_whitelabel_monthly
   -- if prod -- analytics.connectivity.fact_organization_whitelabel_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:12/16/24;;
## Updated date:12/16/24;;
## Description:'This model returns active months of organizations using Whitelabel with one row per organization_id and month.';;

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
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_month ;;
    description: "The month of reporting."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: whitelabel_setting_id {
    type: string
    sql: ${TABLE}.whitelabel_setting_id ;;
    description: "ID of the Whitelabel setting."
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization when registering on Deel platform"
    }

  dimension: first_active_month {
    type: date
    sql: ${TABLE}.first_active_month ;;
    description: "The first month of activity."
  }

  dimension: last_active_month {
    type: date
    sql: ${TABLE}.last_active_month ;;
    description: "The last month of activity."
  }

  dimension_group: whitelabel_enabled_at {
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
    sql: ${TABLE}.whitelabel_enabled_at ;;
    description: "Timestamp for when the Whitelabel setting was enabled."
  }

  dimension_group: whitelabel_disabled_at {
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
    sql: ${TABLE}.whitelabel_disabled_at ;;
    description: "Timestamp for when the Whitelabel setting was disabled."
  }

#}

}

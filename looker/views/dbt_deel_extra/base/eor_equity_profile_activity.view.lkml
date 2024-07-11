view: eor_equity_profile_activity {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_extra.eor_equity_profile_activity
   -- if prod -- analytics.dbt_deel_extra.eor_equity_profile_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:07/10/24;;
## Updated date:07/10/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique Key"
  }

  # dimension: date {
  #   type: date
  #   group_label: "Dates"
  #   sql: ${TABLE}.date ;;
  #   description: "Any day from 2018 until current date"
  # }

  dimension_group: date {
    type: time
    group_label: "Dates"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    description: "Any day from 2018 until current date"
    sql: ${TABLE}.date ;;
  }

  dimension: equity_enabled_profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.equity_enabled_profile_id ;;
    description: "PK of the table"
  }

  dimension: organization_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
  }

  dimension: enabled_as_type {
    type: string
    group_label: "EOR Equity Profile info"
    sql: ${TABLE}.enabled_as_type ;;
    description: "Type of grant that the profile is enabled to Equity service"
  }

  dimension: is_enabled {
    type: yesno
    group_label: "EOR Equity Profile info"
    sql: ${TABLE}.is_enabled ;;
    description: "Flag that indicates if the profile is enabled to Equity service"
  }

  dimension_group: activated_at {
    type: time
    group_label: "Dates"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Activation date of the profile for eor equity service"
  }

  dimension_group: deactivated_at {
    type: time
    group_label: "Dates"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deactivated_at ;;
    description: "Deactivation date of the profile for eor equity service"
  }

#}

}

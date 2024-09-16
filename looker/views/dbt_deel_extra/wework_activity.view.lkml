view: wework_activity {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_extra.coworking_activity
   -- if prod -- analytics.dbt_deel_extra.coworking_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:09/16/24;;
## Updated date:09/16/24;;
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
    primary_key: yes
    hidden:  yes
  }

  dimension: coworking_accesses_id {
    type: number
    sql: ${TABLE}.coworking_accesses_id ;;
    description: "Unique of a unique coworking subscription. This is the primary key of this table"
    group_label: "IDs"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID attached to a given coworking subscription"
    group_label: "IDs"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization tied to the contract id"
    group_label: "IDs"
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Whether the date is the last day of the given month or the current date"
    group_label: "Activity dates"
  }

  dimension_group: date {
    label: "Date"
    type: time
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
    sql: ${TABLE}.date ;;
    description: "Any day from 2018 until current date"
    group_label: "Activity dates"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of when a given subscription was created"
    group_label: "Activity dates"
  }

  dimension_group: activated_at {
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
    sql: ${TABLE}.activated_at ;;
    description: "Timestamp of when a given subscription was activated. Here activated means
    when the status of the subscription = ACTIVE"
    group_label: "Activity dates"
  }

  dimension_group: cancelled_at {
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
    sql: ${TABLE}.cancelled_at ;;
    description: "Timestamp of when a given subscription was cancelled"
    group_label: "Activity dates"
  }

  measure: count_distinct {
    label: "Count Distinct Active WeWork IDs"
    type: count_distinct
    sql: ${TABLE}.coworking_accesses_id ;;
  }



  measure: count_distinct_contracts {
    label: "Count Distinct Contracts"
    type: count_distinct
    sql: ${contract_id} ;;
  }

#}

}

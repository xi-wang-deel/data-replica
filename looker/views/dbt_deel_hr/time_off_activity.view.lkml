view: time_off_activity {
  sql_table_name: dbt_deel_time_off.time_off_activity ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO_GARCIA' ;;
## Created date:12/06/23;;
## Updated date:12/06/23;;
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

  dimension: time_off_activity_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.time_off_activity_id ;;
    description: "unique primary key"
  }

  dimension_group: date {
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
    description: "rolling 90 day window"
    sql: ${TABLE}."SPINE_DATE";;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "FK to public.Organizations.id"
  }

  dimension: org_churn_month {
    type: date
    sql: ${TABLE}.org_churn_month ;;
    description: "the date at which the organization churned (regardless of whether they are active now), if null, the organization never churned"
  }

  dimension: id {
    type: number
    sql: ${TABLE}.id ;;
    description: "id of the profile that requested the time off"
  }

  dimension: time_off_id {
    type: number
    sql: ${TABLE}.time_off_id ;;
    description: "Id for each time off record in table"
  }

  dimension: requested_at {
    type: date
    sql: ${TABLE}.requested_at ;;
    description: "Timestamp of when time off was requested by requestor"
  }

  dimension: active_on_day {
    type: yesno
    sql: ${TABLE}.active_on_day ;;
    description: "a boolean that indiciates if a time off request was made on that date"
  }

  dimension: active_on_90_following_days {
    type: yesno
    sql: ${TABLE}.active_on_90_following_days ;;
    description: "a boolean that indicates if a time off request was made on the spine date or within the following 90 days"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [organization_id]
  }

#}

}

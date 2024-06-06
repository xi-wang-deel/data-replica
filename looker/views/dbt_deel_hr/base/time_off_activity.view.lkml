view: time_off_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_time_off.time_off_activity
    -- if prod -- analytics.dbt_deel_time_off.time_off_activity
    ;;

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

  dimension_group: activity {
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
    description: "Activity date"
    sql: ${TABLE}.date ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Contract type to which the Time Off activity belongs to"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization to which the time off activity belongs to"
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment to which the Time Off activity belongs to"
  }

  dimension: months_since_onboarding {
    type: string
    sql: ${TABLE}.time_since_onboarding ;;
    description: "Months since organization has been onboarded"
  }

  dimension: active_workers_on_date {
    type: number
    sql: ${TABLE}.count_active_workers_on_date ;;
    description: "Number of active workers on a given date for an organization"
  }

  dimension: requestors_on_date {
    type: number
    sql: ${TABLE}.count_requestors_on_date ;;
    description: "Number of time off requestors on a given date for an organization"
  }

  dimension: requestors_last_3_months {
    type: number
    sql: ${TABLE}.count_requestors_last_3_months ;;
    description: "For a given date, this dimension shows the number of requestors that existed in the prior 3 months for a given org"
  }

  dimension: requestor_to_active_ratio {
    type: number
    sql: ${TABLE}.ratio ;;
    description: "The ratio of requestors to active workers on a given date for a given org"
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

#}

}

view: dim_advance_user {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_fintech.dim_advance_user
   -- if prod -- analytics.dbt_fintech.dim_advance_user
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 04/03/24
## Updated date: 04/03/24
## Description: Table which stores timestamps for cohort analysis in Looker.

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

  dimension: contractor_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.contractor_id ;;
    description: ""
  }

  dimension_group: first_approved {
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
    sql: ${TABLE}.first_approved_at ;;
    description: "The created_at timestamp of the first approved advance."
  }

  dimension_group: first_paid {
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
    sql: ${TABLE}.first_paid_at ;;
    description: "The created_at timestamp of the first paid advance."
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

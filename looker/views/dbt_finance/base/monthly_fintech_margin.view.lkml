view: monthly_fintech_margin {
  sql_table_name: dbt_finance.monthly_fintech_margin ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'AARON_HOCKEY' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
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

  dimension: monthly_fintech_margin_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.monthly_fintech_margin_id ;;
    description: "Surrogate key for fintech margins. Uses type, revenue_usd and month"
  }

  dimension: sub_type {
    type: string
    sql: ${TABLE}.sub_type ;;
    description: "categorization of margin sub type"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "overall type of payout"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "financial provider"
  }

  dimension_group: ref_ {
    type: time
    description: "Month Date"
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.month AS TIMESTAMP_NTZ) ;;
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

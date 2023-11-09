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

  dimension: total_volumes_usd {
    type: number
    sql: ${TABLE}.total_volumes_usd ;;
    description: "total volume payments made out in usd"
  }

  dimension: revenue_usd {
    type: number
    sql: ${TABLE}.revenue_usd ;;
    description: "transactional revenue in USD"
  }

  dimension: cost_usd {
    type: number
    sql: ${TABLE}.cost_usd ;;
    description: "sum of all fees mostly fixed within each transactional payout"
  }

  dimension: margin_usd {
    type: number
    sql: ${TABLE}.margin_usd ;;
    description: "fintech revenue - fintech costs for each payout"
  }

  dimension: month {
  type: string
  sql: ${TABLE}.month ;;
  description: "month date"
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

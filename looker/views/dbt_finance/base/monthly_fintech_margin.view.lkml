view: monthly_fintech_margin {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_finance.monthly_fintech_margin
    -- if prod -- analytics.dbt_finance.monthly_fintech_margin
    ;;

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
    description: "Surrogate key for fintech margins. Uses type, revenue_usd, count_transactions and month"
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

  dimension: is_not_paid_revenue {
    type: yesno
    sql: ${TABLE}.is_not_paid_revenue ;;
    description: "Boolean, true the invoice is not paid"
  }

  dimension_group: ref_ {
    type: time
    description: "Month Date. It uses withdrawal paid_at for contractor withdrawals, transaction created_at for cards, invoice paid_at for payin and receiver_created_at for intercompany"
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
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}

view: rpt_mobility_deel_vs_legalpad_revenue {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.rpt_mobility_deel_vs_legalpad_revenue
    -- if prod -- analytics.dbt_mobility.rpt_mobility_deel_vs_legalpad_revenue
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:10/23/23;;
## Updated date:10/23/23;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [transaction_id,
             stage_name,
             accounting_type,
             revenue_in_usd]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: transaction_id {
    type: string
    sql: ${TABLE}.transaction_id ;;
    description: "Unique identifier for the transaction, for deel revenue streams it is the contract id, for Legalpad is the opportunity id"
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}.stage_name ;;
    description: "For Deel accounted revenue is just closed won, for Legalpad is the stage of the opportunity"
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}.revenue_stream ;;
    description: "For Deel accounted revenue is the revenue stream, either Legalpad or mobility, for Legalpad is just Legalpad"
  }

  dimension: accounting_type {
    type: string
    sql: ${TABLE}.accounting_type ;;
    description: "Differentiator for Deel vs Legalpad"
  }

  dimension_group: sales_revenue_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: cast(${TABLE}.sales_revenue_date as timestamp_ntz) ;;
    description: "For Deel, it is the date the revenue is accrued, for Legalpad the date the opportunity entered the stage"
  }

  dimension: revenue_in_usd {
    type: string
    sql: ${TABLE}.revenue_in_usd ;;
    description: "Amount of revenue accrued in USD"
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

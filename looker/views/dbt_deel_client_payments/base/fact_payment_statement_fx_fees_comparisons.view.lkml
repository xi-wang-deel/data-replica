view: fact_payment_statement_fx_fees_comparisons {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_client_payments.fact_payment_statement_fx_fees_comparisons
    -- if prod -- analytics.dbt_deel_client_payments.fact_payment_statement_fx_fees_comparisons
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov;;
## Created date: 11/06/23;;
## Updated date: 11/06/23;;
## Description: This model stores the comparison between the old and new, increased, FX fees, so we able to calculate the difference, know which clients/invoices were affected and assess the effectiveness of new fees.;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      invoice_id,
      fx_config_key
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: comparison_id {
    type: number
    hidden: yes
    sql: ${TABLE}.comparison_id ;;
    description: "Comparison ID"
  }

  dimension: invoice_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.invoice_id ;;
    description: "Reference to payment statement which use this fx fees"
  }

  dimension: fx_config_key {
    type: string
    sql: ${TABLE}.fx_config_key ;;
    description: "Type of Fx Fees used for the payment statement currency exchange"
  }

  dimension: standard_exchange_fee {
    type: number
    sql: ${TABLE}.standard_exchange_fee ;;
    description: "Exchange fee we would charge if dynamic fx fees were not used"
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
    description: "Registry creation date"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Registry update date"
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

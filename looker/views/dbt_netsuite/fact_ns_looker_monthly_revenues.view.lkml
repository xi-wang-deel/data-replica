view: fact_ns_monthly_revenues {
    view_label: "Netsuite Revenues Monthly"
    derived_table: {
      sql: SELECT
          date_trunc('month',transaction_date) as transaction_date,
          revenue_stream_id,
          sum(transaction_amount) as transaction_amount

      FROM dbt_netsuite.ns_revenues
      group by 1, 2;;
    }

    dimension_group: transaction {
      type: time
      datatype: timestamp
      timeframes: [
        month
      ]
      sql: ${TABLE}.transaction_date ;;
    }

    dimension:revenue_usd {
      type: number
      sql: round(${TABLE}.transaction_amount,2) ;;
    }

    dimension: revenue_stream_id {
      type: string
      primary_key: yes
      sql: ${TABLE}.revenue_stream_id ;;
      description: "Id to Map the Revenue Streams"
    }




####### MEAUSRES  #######

    measure: revenue_in_usd {
      type: sum
      precision: 2
      #value_format: "$0.00"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${revenue_usd} ;;
    }

  }


view: fact_looker_monthly_revenues {
  derived_table: {
    sql: SELECT
          date_trunc('month',revenue_date) as revenue_date,
          revenue_stream_id,
          sum(revenue_in_usd) as revenue_usd

      FROM dbt_revenue.fact_revenues
      group by 1, 2;;
  }

  dimension_group: revenue {
    type: time
    datatype: timestamp
    timeframes: [
      month
    ]
    sql: ${TABLE}.revenue_date ;;
  }

  dimension:revenue_usd {
    type: number
    sql: round(${TABLE}.revenue_usd,2) ;;
  }

  dimension: revenue_stream_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Id to Map the Revenue Streams"
  }




####### MEAUSRES  #######

  measure: revenue_in_usd {
    type: sum
    precision: 2
    #value_format: "$0.00"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${revenue_usd} ;;
  }


}

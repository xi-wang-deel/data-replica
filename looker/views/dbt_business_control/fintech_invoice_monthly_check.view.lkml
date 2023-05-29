  view: fintech_invoice_monthly_checks {
    sql_table_name: "DBT_BUSINESS_CONTROL"."FINTECH_INVOICE_MONTHLY_CHECKS"
      ;;

    dimension_group: analysed_month {
      type: time
      timeframes: [
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."ANALYSED_MONTH" ;;
    }

    dimension: revenue_stream {
      type: string
      sql: ${TABLE}."REVENUE_STREAM" ;;
    }

    dimension: parent_invoice_id {
      type: string
      sql: ${TABLE}."PARENT_INVOICE_ID" ;;
    }

    dimension: currency {
      type: string
      sql: ${TABLE}."CURRENCY" ;;
    }

    dimension: payment_currency {
      type: string
      sql: ${TABLE}."PAYMENT_CURRENCY" ;;
    }

    dimension: parent_fx_rate {
      type: string
      sql: ${TABLE}."PARENT_FX_RATE" ;;
    }

    dimension: parent_calculated_rate {
      type: string
      sql: ${TABLE}."PARENT_CALCULATED_RATE" ;;
    }

    dimension: impact_flags {
      type: string
      sql: ${TABLE}."IMPACT_FLAGS" ;;
    }


    measure: parent_amount_in_local_currency {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PARENT_AMOUNT_IN_LOCAL_CURRENCY" ;;
    }

    measure: parent_amount_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PARENT_AMOUNT_USD" ;;
    }

    measure: child_exchange_fee_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."CHILD_EXCHANGE_FEE_USD" ;;
    }

    measure: parent_exchange_fee_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PARENT_EXCHANGE_FEE_USD" ;;
    }

    measure: revenue_in_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."REVENUE_IN_USD" ;;
    }

    measure: impact {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."IMPACT" ;;
    }



}

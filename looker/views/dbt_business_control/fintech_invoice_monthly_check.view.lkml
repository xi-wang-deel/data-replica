view: fintech_invoice_monthly_checks {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_business_control.fintech_invoice_monthly_checks
        -- if prod -- analytics.dbt_business_control.fintech_invoice_monthly_checks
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

    dimension: provider_fixed_usd {
      type: string
      sql: ${TABLE}."PROVIDER_FIXED_USD" ;;
    }

    dimension: provider_variable_usd {
      type: string
      sql: ${TABLE}."PROVIDER_VARIABLE_USD" ;;
    }

    dimension: payin_spread_flag {
      group_label: "Flags"
      type: string
      sql: ${TABLE}."PAYINSPREAD_FLAG" ;;
    }

    dimension: provider_fixed_flag {
      group_label: "Flags"
      type: string
      sql: ${TABLE}."PROVIDERFIXED_FLAG" ;;
    }

    dimension: provider_variable_flag {
      group_label: "Flags"
      type: string
      sql: ${TABLE}."PROVIDERVARIABLE_FLAG" ;;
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

    measure: payin_spread_revenue_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PAYINSPREAD_REVENUE_IN_USD" ;;
    }

    measure: provider_fixed_revenue_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PROVIDERFIXED_REVENUE_IN_USD" ;;
    }

    measure: provider_variable_revenue_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PROVIDERVARIABLE_REVENUE_IN_USD" ;;
    }

    measure: payin_spread_impact {
      type: sum
      group_label: "Impact Measures"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PAYINSPREAD_IMPACT" ;;
    }

    measure: provider_fixed_impact {
      type: sum
      group_label: "Impact Measures"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PROVIDERFIXED_IMPACT" ;;
    }

    measure: provider_variable_impact {
      type: sum
      group_label: "Impact Measures"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PROVIDERVARIABLE_IMPACT" ;;
    }

}

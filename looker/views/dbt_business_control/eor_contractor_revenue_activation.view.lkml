view: eor_contractor_revenue_activation {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_business_control.eor_contractor_revenue_activation
        -- if prod -- analytics.dbt_business_control.eor_contractor_revenue_activation
        ;;

    dimension_group: analyzed_month {
      type: time
      timeframes: [
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."MONTH" ;;
    }

    dimension: revenue_classification {
      type: string
      sql: ${TABLE}."REVENUE_CLASSIFICATION" ;;
    }

    dimension: contract_id {
      type: string
      sql: ${TABLE}."CONTRACT_ID" ;;
    }

    dimension: activation_flag {
      type: string
      sql: ${TABLE}."ACTIVATION_FLAG" ;;
    }

  measure: count_activated_contracts {
    type: count_distinct
    group_label: "Contract Activity Measures"
    sql: case when ${TABLE}."ACTIVATION_FLAG" = 'activated' then ${TABLE}."CONTRACT_ID" else null end ;;
  }

  measure: count_deactivated_contracts {
    type: count_distinct
    group_label: "Contract Activity Measures"
    sql: case when ${TABLE}."ACTIVATION_FLAG" = 'deactivated' then ${TABLE}."CONTRACT_ID" else null end ;;
  }

  measure: count_no_activity_contracts {
    type: count_distinct
    group_label: "Contract Activity Measures"
    sql: case when ${TABLE}."ACTIVATION_FLAG" = 'no_activation_flag' then ${TABLE}."CONTRACT_ID" else null end ;;
  }

  measure: count_contracts {
    type: count_distinct
    group_label: "Contract Activity Measures"
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

    measure: total_revenue_usd {
      type: sum
      group_label: "Contract Activity Measures"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."TOTAL_REVENUE_USD" ;;
    }

  }

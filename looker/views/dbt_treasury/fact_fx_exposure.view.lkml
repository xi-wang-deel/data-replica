view: fact_fx_exposure {
    sql_table_name: "DBT_TREASURY"."FACT_FX_EXPOSURE"
      ;;


    dimension: currency {
      type: string
      primary_key: yes
      sql: ${TABLE}."CURRENCY" ;;
    }

    dimension: total_exposure_in_usd {
      type: number
      sql: ${TABLE}."TOTAL_EXPOSURE_IN_USD" ;;
    }

  dimension: total_exposure_in_local_currency {
    type: number
    sql: ${TABLE}."TOTAL_EXPOSURE_IN_LOCAL_CURRENCY" ;;
  }

  dimension: fx_rate {
    type: number
    value_format: "0.####"
    sql: ${TABLE}."FX_RATE" ;;
  }


    ########## MEASURES ##################

    measure: count {
      type: count
      drill_fields: []
    }

  measure: sum_total_exposure_in_usd {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."TOTAL_EXPOSURE_IN_USD" ;;
  }

  measure: sum_total_exposure_in_LC {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."TOTAL_EXPOSURE_IN_LOCAL_CURRENCY" ;;
  }


  }

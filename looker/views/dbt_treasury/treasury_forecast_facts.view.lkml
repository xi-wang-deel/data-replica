view: treasury_forecast_facts {
    sql_table_name: "DBT_TREASURY"."TREASURY_FORECAST_FACTS"
      ;;

    dimension: forecast_fact_id {
      type: number
      primary_key: yes
      sql: ${TABLE}."FORECAST_FACT_ID" ;;
    }

    dimension: financial_account_id {
      type: number
      sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
    }

    dimension: forecast_category_id {
      type: string
      sql: ${TABLE}."FORECAST_CATEGORY_ID" ;;
    }

    dimension: forecast_type {
      type: string
      sql: ${TABLE}."FORECAST_TYPE" ;;
    }

    dimension: metadata {
      type: string
      sql: ${TABLE}."METADATA" ;;
    }

    dimension: amount {
      type: number
      sql: ${TABLE}."AMOUNT" ;;
    }

    dimension_group: forecast_date {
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
      sql: CAST(${TABLE}."FORECAST_DATE" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }




    ####### MEASURES ##########

    measure: count {
      type: count
      drill_fields: [detail*]
    }


    measure: sum_amount {
      type: sum
      value_format:"#,##0.00"
      sql: ${TABLE}."AMOUNT" ;;
    }



    ##############
    #---SET DETAIL---#
    ##############

    set: detail {
      fields: [forecast_fact_id, financial_account_id, forecast_type, forecast_date_date, amount]
    }
  }

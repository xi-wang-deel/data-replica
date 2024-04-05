view: contractor_fee_monthly_checks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_business_control.contractor_fee_monthly_checks
    -- if prod -- analytics.dbt_business_control.contractor_fee_monthly_checks
    ;;

    dimension_group: analyzed_month {
      type: time
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."MONTH" ;;
    }

    dimension_group: invoiced_created_at {
      type: time
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."INVOICE_CREATED_AT" ;;
    }

    dimension_group: invoiced_issued_at {
      type: time
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."INVOICE_ISSUED_AT" ;;
    }

    dimension: company_name {
      type: string
      sql: ${TABLE}."COMPANY_NAME" ;;
    }

    dimension: contract_type {
      type: string
      sql: ${TABLE}."CONTRACT_TYPE" ;;
    }

    dimension: contract_OID {
      type: string
      sql: ${TABLE}."CONTRACT_OID" ;;
    }

    dimension: saas_fee_pricing {
      type: string
      sql: ${TABLE}."SAAS_FEE_PRICING" ;;
    }

    dimension: invoice_description {
      type: string
      sql: ${TABLE}."DESCRIPTION" ;;
    }

    dimension: checking_flag {
      type: string
      sql: ${TABLE}."CHECKING_FLAG" ;;
    }

    dimension: team_ID {
      type: string
      sql: ${TABLE}."TEAM_ID" ;;
    }

    dimension: contract_ID {
      type: string
      sql: ${TABLE}."CONTRACT_ID" ;;
    }

    dimension: organization_ID {
      type: string
      sql: ${TABLE}."ORGANIZATION_ID" ;;
    }

    dimension: month_description {
      type: string
      sql: ${TABLE}."MONTH_DESCRIPTION" ;;
    }

    dimension: invoice_ID {
      type: string
      sql: ${TABLE}."INVOICE_ID" ;;
    }

    measure: saas_fee_contract_amount {
      type: sum
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."SAAS_FEE_CONTRACT_AMOUNT" ;;
    }

    measure: charged_saas_fee {
      type: sum
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."CHARGED_SAAS_FEE" ;;
    }

    measure: total_impact {
      type: sum
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."TOTAL_IMPACT" ;;
    }

    measure: standard_price_deviation {
      type: sum
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."STANDARD_PRICE_DEVIATION" ;;
    }

  }

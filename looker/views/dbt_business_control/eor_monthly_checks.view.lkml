view: eor_monthly_checks {
    sql_table_name: "DBT_BUSINESS_CONTROL"."EOR_MONTHLY_CHECKS"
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
      sql: ${TABLE}."ANALYZED_MONTH" ;;
    }

    dimension_group: contract_creation_at {
      type: time
      group_label: "Contract Info"
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."CONTRACT_CREATION_DATE" ;;
    }

    dimension_group: contract_effective_at {
      type: time
      group_label: "Contract Info"
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."CONTRACT_EFFECTIVE_DATE" ;;
    }

    dimension_group: contract_completion_at {
      type: time
      group_label: "Contract Info"
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."CONTRACT_COMPLETION_DATE" ;;
    }

    dimension_group: invoice_issued_date {
      type: time
      group_label: "Invoice Info"
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."INVOICE_ISSUED_DATE" ;;
    }

    dimension: contract_id {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."CONTRACT_ID" ;;
    }

    dimension: contract_oid {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."CONTRACT_OID" ;;
    }

    dimension: contract_type {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."CONTRACT_TYPE" ;;
    }

    dimension: organization_id {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."ORGANIZATION_ID" ;;
    }

    dimension: invoice_id {
      type: string
      group_label: "Invoice Info"
      sql: ${TABLE}."INVOICE_ID" ;;
    }

    dimension: currency {
      type: string
      group_label: "Invoice Info"
      sql: ${TABLE}."CURRENCY" ;;
    }

    dimension: organization_name {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."ORGANIZATION_NAME" ;;
    }

    dimension: salary_check {
      type: string
      group_label: "Checks"
      sql: ${TABLE}."SALARY_CHECK" ;;
    }

    dimension: management_fee_check {
      type: string
      group_label: "Checks"
      sql: ${TABLE}."MANAGEMENT_FEE_CHECK" ;;
    }

    measure: management_fee_usd {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."MANAGEMENT_FEE_USD" ;;
    }

    measure: original_management_fee {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."ORIGINAL_MANAGEMENT_FEE" ;;
    }

    measure: total_eor_usd_amount {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."TOTAL_EOR_USD_AMOUNT" ;;
    }

    measure: total_eor_original_amount {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."TOTAL_EOR_ORIGINAL_AMOUNT" ;;
    }


 }

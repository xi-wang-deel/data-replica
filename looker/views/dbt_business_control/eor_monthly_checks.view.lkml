view: eor_monthly_checks {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_business_control.eor_monthly_checks
        -- if prod -- analytics.dbt_business_control.eor_monthly_checks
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

    dimension_group: payment_cycle_start {
      type: time
      group_label: "Invoice Info"
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."PAYMENT_CYCLE_START" ;;
    }

    dimension_group: payment_cycle_end {
      type: time
      group_label: "Invoice Info"
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."PAYMENT_CYCLE_END" ;;
  }

    dimension_group: exclusivity_end {
      type: time
      group_label: "Contract Info"
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."EXCLUSIVITY_END" ;;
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

    dimension: EOR_type {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."EOR_TYPE" ;;
    }

    dimension: country {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."COUNTRY" ;;
    }

    dimension: deel_region {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."DEEL_REGION" ;;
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

    dimension: invoice_fx_rate {
      type: string
      group_label: "Invoice Info"
      sql: ${TABLE}."INVOICE_FX_RATE" ;;
    }

    dimension: invoice_description {
      type: string
      group_label: "Invoice Info"
      sql: ${TABLE}."INVOICE_DESCRIPTION" ;;
    }

    dimension: organization_name {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."ORGANIZATION_NAME" ;;
    }

    dimension: termination_type {
      type: string
      group_label: "Contract Info"
      sql: ${TABLE}."TERMINATION_TYPE" ;;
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

    dimension: payment_FX_check {
      type: string
      group_label: "Checks"
      sql: ${TABLE}."PAYMENT_FX_CHECK" ;;
    }

    dimension: invoice_FX_check {
      type: string
      group_label: "Checks"
      sql: ${TABLE}."INVOICE_FX_CHECK" ;;
    }

    dimension: contract_category {
      type: string
      group_label: "Checks"
      sql: ${TABLE}."CONTRACT_CATEGORY" ;;
    }

    measure: payment_management_fee_USD {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."PAYMENT_MANAGEMENT_FEE_USD" ;;
    }

    measure: invoice_management_fee_USD {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."INVOICE_MANAGEMENT_FEE_USD" ;;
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

    measure: contract_mgmt_fee {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."CONTRACT_MGMT_FEE" ;;
    }

    measure: mgmt_fee_impact_USD {
      type: sum
      group_label: "Amounts"
      value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
      sql: ${TABLE}."MGMT_FEE_IMPACT_USD" ;;
    }

 }

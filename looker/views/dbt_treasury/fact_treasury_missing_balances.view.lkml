view: fact_treasury_missing_balances {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_MISSING_BALANCES"
    ;;


  ################
  #---  SETS  ---#
  ################

  set: detail {
    fields: [
      balance_creation_status,
      balance_creation_status_agg,
      balance_id,
      balance_usd,
      creator_type,
      currency,
      delayed_date,
      financial_account_id,
      has_missing_balance
    ]
  }

  ######################
  #---  dimensions  ---#
  ######################

  dimension: balance_creation_status {
    type: string
    description: "describes when balance was added relative to the actual date of occurrence"
    sql: ${TABLE}."BALANCE_CREATION_STATUS" ;;
  }

  dimension: balance_creation_status_agg {
    type: string
    description: "string which captures health of balances added one day after they occur"
    sql: ${TABLE}."BALANCE_CREATION_STATUS_AGG" ;;
  }

  dimension: balance_id {
    type: number
    group_label: "IDs"
    description: "Unique treasury balance identifier for each balance record"
    sql: ${TABLE}."BALANCE_ID" ;;
  }

  dimension: balance_id_financial_account_id_date {
    type: string
    group_label: "IDs"
    primary_key: yes
    hidden: yes
    sql: concat(coalesce(${balance_id},0), coalesce(${financial_account_id},0), ${delayed_date}) ;;
  }

  dimension: balance_usd {
    type: number
    description: "Balance amout in USD"
    sql: ${TABLE}."USD_BALANCE" ;;
  }

  dimension: creator_type {
    type: string
    description: "String that identifies if the transaction was created by a admin or system"
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: currency {
    type: string
    description: "Balance Currency"
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension_group: delayed {
    type: time
    description: "Date timestamp that is used to ensure there is a date for each financial_account_id daily regardless of presence in joining tables. Requested 7 days delayed"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DELAYED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ref {
    type: time
    description: "Date timestamp that is used to ensure there is a date for each financial_account_id daily regardless of presence in joining tables"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."REF_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_system_creator_type_at {
    type: time
    description: "First date the financial_account_id had a creator_type = 'System'"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_SYSTEM_CREATOR_TYPE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: financial_account_id {
    type: number
    group_label: "IDs"
    description: "Unique identifier of each TMS financial account"
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: has_system_creator_type {
    type: yesno
    group_label: "Booleans"
    description: "boolean flag which indicates if a financial account had a creator_type = 'System'"
    sql: ${TABLE}."HAS_SYSTEM_CREATOR_TYPE" ;;
  }

  dimension: has_missing_balance {
    type: yesno
    group_label: "Booleans"
    description: "Boolean flag which incates if the Financial account + date had a balance"
    sql: ${TABLE}."HAS_MISSING_BALANCE" ;;
  }

  dimension: diff_ref_date_and_current_date{
    type: number
    group_label: "Calculated Fields"
    label: "Diff: Ref Date - Current Date"
    description: "difference between the ref_date and the current date"
    sql: datediff(day, ${ref_date}, current_date()) ;;
  }

  measure: count {
    type: count_distinct
    sql: ${balance_id_financial_account_id_date} ;;
    drill_fields: [detail*]
  }

  measure: total_balance_usd {
    type: sum
    group_label: "Financial"
    description: "Sum of balance USD"
    sql: ${balance_usd} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [detail*]
  }

  measure: total_missing_or_late_balances {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of missing or late balances"
    sql: iff(${balance_creation_status} = 'missing_balance'
            OR ${balance_creation_status} = 'balance_created_after_reference_date_after_7_or_more_days',${balance_id_financial_account_id_date},null) ;;
    drill_fields: [detail*]
  }

  measure: total_missing_balances {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of missing balances"
    sql: iff(${balance_creation_status} = 'missing_balance',${balance_id_financial_account_id_date},null) ;;
    drill_fields: [detail*]
  }

  measure: total_late_balances {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of late balances"
    sql: iff(${balance_creation_status} = 'balance_created_after_reference_date_after_7_or_more_days',${balance_id_financial_account_id_date},null) ;;
    drill_fields: [detail*]
  }

  measure: total_on_time_balances {
    type: number
    group_label: "Count of balances"
    description: "Total - Total_missing_or_late_balances"
    sql: ${count} - ${total_missing_or_late_balances};;
    drill_fields: [detail*]
  }

  measure: percentage_missing_or_late_balances {
    type: number
    description: "total_missing_or_late_balances / Total"
    value_format_name: percent_0
    sql: DIV0(${total_missing_or_late_balances},${count});;
    drill_fields: [detail*]
  }

  measure: count_fin_accounts_without_system_upload {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of accounts without at least one creator_type = 'System'"
    sql: iff(${has_system_creator_type}=true,null,${financial_account_id});;
    drill_fields: [detail*]
  }

  measure: count_distinct_financial_account_id {
    type: count_distinct
    group_label: "Count of balances"
    description: "Count of accounts without at least one creator_type = 'System'"
    sql: ${financial_account_id};;
    drill_fields: [detail*]
  }

  measure: percentage_fin_accounts_without_system_upload {
    type: number
    description: "count_fin_accounts_without_system_upload / count_distinct_financial_account_id"
    value_format_name: percent_0
    sql: DIV0(${count_fin_accounts_without_system_upload},${count_distinct_financial_account_id});;
    drill_fields: [detail*]
  }
}

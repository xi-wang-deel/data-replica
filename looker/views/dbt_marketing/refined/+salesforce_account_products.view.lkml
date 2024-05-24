include: "/looker/views/dbt_marketing/base/salesforce_account_products.view.lkml"
view: +salesforce_account_products {
  measure: num_accounts {
    type: count_distinct
    sql: ${account_id} ;;
    label: "# Accounts"
    description: "Number of accounts"
  }

  measure: num_accounts_marketing_qualified {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      marketing_qualified_date: "-NULL"
    ]
    group_label: "Prospecting Metrics"
    label: "# MQA"
    description: "Number of accounts with at least one marketing qualified contact for the product in question"
  }

  measure: num_accounts_sales_ready {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      sales_ready_date: "-NULL"
    ]
    group_label: "Prospecting Metrics"
    label: "# SRA"
    description: "Number of accounts with at least one sales ready contact for the product in question"
  }

  measure: num_accounts_sales_working {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      sales_working_date: "-NULL"
    ]
    group_label: "Prospecting Metrics"
    label: "# SWA"
    description: "Number of accounts with at least one sales working contact for the product in question"
  }

  measure: num_accounts_sales_qualified_new_business {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      new_business_sales_qualified_date: "-NULL"
    ]
    group_label: "Prospecting Metrics"
    label: "# SQA - New Business"
    description: "Number of accounts with at least one sales qualified New Business opportunity for the product in question"
  }

  measure: num_accounts_closed_won_new_business {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      new_business_closed_won_date: "-NULL"
    ]
    group_label: "Prospecting Metrics"
    label: "# Closed Won - New Business"
    description: "Number of accounts with at least one closed won New Business opportunity for the product in question"
  }

  measure: num_accounts_sales_qualified_upsell {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      upsell_sales_qualified_date: "-NULL"
    ]
    group_label: "Sales Metrics"
    label: "# SQA - Upsell"
    description: "Number of accounts with at least one sales qualified Upsell opportunity for the product in question"
  }

  measure: num_accounts_closed_won_upsell {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      upsell_closed_won_date: "-NULL"
    ]
    group_label: "Sales Metrics"
    label: "# Closed Won - Upsell"
    description: "Number of accounts with at least one closed won Upsell opportunity for the product in question"
  }

  measure: num_accounts_sales_qualified_cross_sell {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      cross_sell_sales_qualified_date: "-NULL"
    ]
    group_label: "Sales Metrics"
    label: "# SQA - Cross-sell"
    description: "Number of accounts with at least one sales qualified Cross-sell opportunity for the product in question"
  }

  measure: num_accounts_closed_won_cross_sell {
    type: count_distinct
    sql: ${account_id} ;;
    filters: [
      cross_sell_closed_won_date: "-NULL"
    ]
    group_label: "Sales Metrics"
    label: "# Closed Won - Cross-sell"
    description: "Number of accounts with at least one closed won Cross-sell opportunity for the product in question"
  }

  measure: mqa_to_sra {
    type: number
    sql: ${num_accounts_sales_ready} / nullif(${num_accounts_marketing_qualified}, 0) ;;
    group_label: "Ratios"
    label: "% MQA > SRA"
    description: "% of Marketing Qualified Accounts that reached Sales Ready status"
    value_format_name: percent_1
  }

  measure: mqa_to_swa {
    type: number
    sql: ${num_accounts_sales_working} / nullif(${num_accounts_marketing_qualified}, 0) ;;
    group_label: "Ratios"
    label: "% MQA > SWA"
    description: "% of Marketing Qualified Accounts that reached Sales Working status"
    value_format_name: percent_1
  }

  measure: swa_to_sqa {
    type: number
    sql: ${num_accounts_sales_qualified_new_business} / nullif(${num_accounts_sales_working}, 0) ;;
    group_label: "Ratios"
    label: "% SWA > SQA"
    description: "% of Sales Working Accounts that reached Sales Qualified status. Note: only New Business opportunities taken into account"
    value_format_name: percent_1
  }

  measure: new_business_sqa_to_closed_won {
    type: number
    sql: ${num_accounts_closed_won_new_business} / nullif(${num_accounts_sales_qualified_new_business}, 0) ;;
    group_label: "Ratios"
    label: "% SQA to Closed Won - New Business"
    description: "% of New Business Sales Qualified Accounts that are Closed Won"
    value_format_name: percent_1
  }

  measure: upsell_sqa_to_closed_won {
    type: number
    sql: ${num_accounts_closed_won_upsell} / nullif(${num_accounts_sales_qualified_upsell}, 0) ;;
    group_label: "Ratios"
    label: "% SQA to Closed Won - Upsell"
    description: "% of Upsell Sales Qualified Accounts that are Closed Won"
    value_format_name: percent_1
  }

  measure: cross_sell_sqa_to_closed_won {
    type: number
    sql: ${num_accounts_closed_won_cross_sell} / nullif(${num_accounts_sales_qualified_cross_sell}, 0) ;;
    group_label: "Ratios"
    label: "% SQA to Closed Won - Cross-sell"
    description: "% of Upsell Sales Qualified Accounts that are Closed Won"
    value_format_name: percent_1
  }

}

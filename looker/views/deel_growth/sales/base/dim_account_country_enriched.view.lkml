view: dim_account_country_enriched {
  sql_table_name:
   -- if dev -- dev_analytics.sales.dim_account_country_enriched
   -- if prod -- analytics.sales.dim_account_country_enriched
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:07/21/25;;
## Updated date:07/21/25;;
## Description:  Model for Country detail for each Salesforce account;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique key based on account and country combo"
    primary_key: yes
    hidden: yes
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Salesforce Account ID"
    group_label: "IDs"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
    group_label: "IDs"
  }

  dimension: country_iso_2 {
    type: string
    sql: ${TABLE}.country_iso_2 ;;
    description: "Iso 2 code of the country"
    group_label: "Country"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Name of the country"
    group_label: "Country"
  }

  dimension: contract_product_list {
    type: string
    sql: ${TABLE}.contract_product_list ;;
    description: "List of product with revenue in the last 2 months in the country"
    group_label: "Products"
  }

  dimension: country_source_list {
    type: string
    hidden:  yes
    sql: ${TABLE}.country_source_list ;;
    description: "List of sources that provide information about the country for that org"
  }

  dimension: estimated_employee_count {
    type: number
    sql: ${TABLE}.estimated_employee_count ;;
    description: "Estimated number of employees"
    group_label: "Numerics"
  }

  dimension: last_2_months_revenue {
    type: number
    sql: ${TABLE}.last_2_months_revenue ;;
    description: "Sum of the last 2 months of revenue in that country"
    group_label: "Numerics"
  }

  dimension: active_contracts {
    type: number
    sql: ${TABLE}.active_contracts ;;
    description: "count unique of contracts in the last 2 months for that country"
    group_label: "Numerics"
  }

  measure: sum_estimated_employee {
    group_label: "Counts"
    label: "# Employees"
    type: sum
    description: "Sum of estimated number of employees per country"
    sql: ${estimated_employee_count} ;;
  }

  measure: sum_last_2_months_revenue {
    group_label: "Counts"
    label: "$ Last 2 Months Revenue"
    type: sum
    description: "Sum of the revenue for the last 2 months"
    sql: ${last_2_months_revenue} ;;
  }

  measure: count_active_contracts {
    group_label: "Counts"
    label: "# Active Contracts"
    type: sum
    description: "Count of active contracts."
    sql: ${active_contracts} ;;
  }
#}

}

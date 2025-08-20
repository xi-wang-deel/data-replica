view: dim_account_enriched {
  sql_table_name:
  -- if dev -- dev_analytics.sales.dim_account_enriched
  -- if prod -- analytics.sales.dim_account_enriched
  ;;

  dimension: account_id {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.account_id ;;
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
  }

  dimension: website {
    type: string
    group_label: "Company Information"
    sql: ${TABLE}.website ;;
  }

  dimension: account_name {
    type: string
    group_label: "Company Information"
    sql: ${TABLE}.account_name ;;
  }

  dimension: num_employees_enriched {
    label: "# Employees"
    type: number
    group_label: "Company Size"
    value_format_name: decimal_0
    sql: ${TABLE}.num_employees_enriched ;;
  }

  dimension: segment_enriched {
    label: "Segment"
    type: string
    group_label: "Company Size"
    sql: ${TABLE}.segment_enriched ;;
  }

  dimension: sub_segment_enriched {
    label: "Sub-Segment"
    type: string
    group_label: "Company Size"
    sql: ${TABLE}.sub_segment_enriched ;;
  }

  dimension: hq_country_name_enriched {
    label: "HQ Country"
    type: string
    group_label: "Company Location"
    sql: ${TABLE}.hq_country_name_enriched ;;
  }

  dimension: hq_country_iso_2_enriched {
    label: "HQ Country ISO Code"
    type: string
    group_label: "Company Location"
    sql: ${TABLE}.hq_country_iso_2_enriched ;;
  }

  dimension: region {
    label: "HQ Region"
    type: string
    group_label: "Company Location"
    sql: ${TABLE}.region_enriched ;;
  }

  dimension: sub_region {
    label: "HQ Sub-Region"
    type: string
    group_label: "Company Location"
    sql: ${TABLE}.sub_region_enriched ;;
  }

  dimension: industry {
    label: "Industry"
    type: string
    group_label: "Company Information"
    sql: ${TABLE}.industry_enriched ;;
  }

  dimension: total_funding_amount {
    label: "Total Funding Amount"
    type: number
    group_label: "Company Funding"
    value_format_name: usd
    sql: ${TABLE}.total_funding_amount_enriched ;;
  }

  dimension: latest_funding_amount {
    label: "Latest Funding Amount"
    type: number
    group_label: "Company Funding"
    value_format_name: usd
    sql: ${TABLE}.latest_funding_amount_enriched ;;
  }

  dimension_group: latest_funding_date {
    label: "Latest Funding Date"
    type: time
    group_label: "Company Funding"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_funding_date_enriched ;;
    description: ""
  }

  dimension: latest_funding_round {
    label: "Latest Funding Round"
    type: string
    group_label: "Company Funding"
    sql: ${TABLE}.latest_funding_round_enriched ;;
  }

  dimension: year_founded {
    label: "Year Founded"
    type: string
    group_label: "Company Information"
    sql: ${TABLE}.year_founded_enriched ;;
  }

  dimension: annual_revenue {
    label: "Annual Revenue"
    type: number
    group_label: "Company Information"
    value_format_name: usd
    sql: ${TABLE}.annual_revenue_enriched ;;
  }

  dimension: ownership_type {
    label: "Ownership Type"
    type: string
    group_label: "Company Information"
    sql: ${TABLE}.ownership_type_enriched ;;
  }

  dimension: job_openings {
    label: "Job Openings"
    type: number
    group_label: "Company Information"
    value_format_name: decimal_0
    sql: ${TABLE}.job_openings_enriched ;;
  }

  dimension: employee_growth_1_year {
    label: "Employee Growth 1 Year"
    type: number
    group_label: "Company Size"
    value_format_name: percent_2
    sql: ${TABLE}.employee_growth_1_year_enriched ;;
  }

  dimension: employee_growth_2_year {
    label: "Employee Growth 2 Year"
    type: number
    group_label: "Company Size"
    value_format_name: percent_2
    sql: ${TABLE}.employee_growth_2_year_enriched ;;
  }

  dimension: number_of_locations {
    label: "Number Of Locations"
    type: number
    group_label: "Company Location"
    value_format_name: decimal_0
    sql: ${TABLE}.number_of_locations_enriched ;;
  }

  dimension: marketing_budget {
    label: "Marketing Budget"
    type: number
    group_label: "Company Budget"
    value_format_name: usd
    sql: ${TABLE}.marketing_budget_enriched ;;
  }

  dimension: finance_budget {
    label: "Finance Budget"
    type: number
    group_label: "Company Budget"
    value_format_name: usd
    sql: ${TABLE}.finance_budget_enriched ;;
  }

  dimension: it_budget {
    label: "It Budget"
    type: number
    group_label: "Company Budget"
    value_format_name: usd
    sql: ${TABLE}.it_budget_enriched ;;
  }

  dimension: hr_budget_enriched {
    label: "Hr Budget"
    type: number
    group_label: "Company Budget"
    value_format_name: usd
    sql: ${TABLE}.hr_budget_enriched ;;
  }

  dimension: num_employees_enriched_source {
    label: "Employee Source"
    type: string
    group_label: "Enrichment Sources"
    sql: ${TABLE}.num_employees_enriched_source ;;
  }

  dimension: hq_country_iso_2_enriched_source {
    label: "HQ Source"
    type: string
    group_label: "Enrichment Sources"
    sql: ${TABLE}.hq_country_iso_2_enriched_source ;;
  }

  dimension_group: last_enrichment {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.last_enrichment_date ;;
  }
}

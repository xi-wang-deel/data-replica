view: dim_country {
  sql_table_name: "DBT"."DIM_COUNTRY"
    ;;

  dimension: alpha_2 {
    type: string
    sql: ${TABLE}."ALPHA_2" ;;
    description: "Two digit country code."
  }

  dimension: alpha_32 {
    type: string
    sql: ${TABLE}."ALPHA_3" ;;
    description: "Three digit country code."
  }

  dimension: alpha_3 {
    type: string
    sql: ${TABLE}."ALPHA_3" ;;
    description: "Three digit country code."
  }

  dimension: common_name {
    type: string
    sql: ${TABLE}."COMMON_NAME" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: currency_code {
    type: string
    sql: ${TABLE}."CURRENCY_CODE" ;;
  }

  # dimension: currency_number {
  #   type: number
  #   hidden: yes
  #   sql: ${TABLE}."CURRENCY_NUMBER" ;;
  # }

  dimension: deel_region {
    type: string
    sql: ${TABLE}."DEEL_REGION" ;;
  }

  dimension: subregion {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
    description: "Deel subregion."
  }

  dimension: deel_supported {
    type: yesno
    sql: ${TABLE}."DEEL_SUPPORTED" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."NAME" ;;
  }

  dimension: country_id {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNTRY_ID" ;;
  }

  dimension: official_name {
    type: string
    sql: ${TABLE}."OFFICIAL_NAME" ;;
  }

  dimension: rating {
    type: string
    sql: ${TABLE}."RATING" ;;
    description: "Operational risk rating: Low, Medium, High, Extreme."
  }

  dimension: webflow_name {
    type: string
    sql: ${TABLE}."WEBFLOW_NAME" ;;
  }

  dimension: deel_mobility_region {
    type: string
    sql: ${TABLE}."DEEL_MOBILITY_REGION" ;;
  }

  dimension: region_tier {
    description: "Region and Tier grouping of countries by Paid Marketing team. Source gsheet: https://docs.google.com/spreadsheets/d/1q0U-Q9XsU-CD1yFB9zvishXDQItGI-uyA_i98_WcSBw"
    type: string
    sql: ${TABLE}."MKT_REGION_TIER" ;;
  }

  dimension: zendesk_employee_country {
    type: string
    sql: ${TABLE}."ZENDESK_EMPLOYEE_COUNTRY" ;;
  }

  dimension: zendesk_destination_country {
    type: string
    sql: 'mobility_'||${TABLE}."ZENDESK_EMPLOYEE_COUNTRY" ;;
  }

  dimension: sales_region {
    type: string
    group_label: "Sales Team's Definitions"
    sql: ${TABLE}."SALES_REGION" ;;
  }

  dimension: sales_subregion {
    type: string
    group_label: "Sales Team's Definitions"
    sql: ${TABLE}."SALES_SUBREGION" ;;
  }

  dimension: sales_tier {
    type: string
    group_label: "Sales Team's Definitions"
    sql: ${TABLE}."SALES_TIER" ;;
  }

  dimension: sales_team {
    type: string
    group_label: "Sales Team's Definitions"
    sql: ${TABLE}."SALES_TEAM" ;;
  }

  dimension: is_european_union {
    type: yesno
    sql: case when ${alpha_2} in ('AT', 'BE', 'BG', 'CY', 'CZ', 'DE', 'DK', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', 'HU', 'IE', 'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PL', 'PT', 'RO', 'SE', 'SI', 'SK') then true else false end ;;
  }

  measure: count {
    type: count
  }

}

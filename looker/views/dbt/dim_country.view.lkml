view: dim_country {
  sql_table_name:
    -- if dev -- dev_analytics.utils.dim_country
    -- if prod -- analytics.utils.dim_country
    ;;

  dimension: alpha_2 {
    type: string
    sql: ${TABLE}."ALPHA_2" ;;
    description: "Two digit country code."
    map_layer_name: countries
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

  #dimension: tier {
  #  description: "Tier grouping of countries by Paid Marketing team"
  #  type: string
  #  sql: ${TABLE}."REGION_TIER" ;;
  #}

  dimension: region_tier {
    description: "Region and Tier grouping of countries by Paid Marketing team"
    type: string
    sql: ${TABLE}."REGION_TIER" ;;
    #sql: ${deel_region} || '-' || ${tier} ;;
  }

  dimension: zendesk_employee_country {
    type: string
    sql: ${TABLE}."ZENDESK_EMPLOYEE_COUNTRY" ;;
  }

  dimension: zendesk_destination_country {
    type: string
    sql: 'mobility_'||${TABLE}."ZENDESK_EMPLOYEE_COUNTRY" ;;
  }

  dimension: is_european_union {
    type: yesno
    sql: ${TABLE}.is_european_union ;;
  }

  dimension: payroll_region {
    type: string
    hidden: yes
    sql: ${TABLE}.payroll_regions ;;
  }

  dimension: payroll_subregion {
    type: string
    hidden: yes
    sql: ${TABLE}.payroll_subregions ;;
  }

  dimension: payroll_region_tier {
    type: string
    hidden: yes
    sql: ${TABLE}.payroll_regions ;;
  }

  measure: count {
    type: count
  }

}

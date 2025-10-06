view: growth_tools_events {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.growth_tools_events
    -- if prod -- analytics.dbt_product.growth_tools_events
    ;;

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }

  dimension_group: event_timestamp {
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
    sql: ${TABLE}."EVENT_TIMESTAMP" ;;
  }

  dimension: global_parameter_account {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_ACCOUNT" ;;
  }

  dimension: global_parameter_deel_internal {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_DEEL_INTERNAL" ;;
  }

  dimension: global_parameter_env {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_ENV" ;;
  }

  dimension: global_parameter_language {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_LANGUAGE" ;;
  }

  dimension: global_parameter_page_path {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_PAGE_PATH" ;;
  }

  dimension: global_parameter_profile_id {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_PROFILE_ID" ;;
  }

  dimension: global_parameter_user_id {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_USER_ID" ;;
  }

  dimension: global_parameter_version {
    type: string
    sql: ${TABLE}."GLOBAL_PARAMETER_VERSION" ;;
  }

  dimension: heap_browser {
    type: string
    sql: ${TABLE}."HEAP_BROWSER" ;;
  }

  dimension: heap_city {
    type: string
    sql: ${TABLE}."HEAP_CITY" ;;
  }

  dimension: heap_country {
    type: string
    sql: ${TABLE}."HEAP_COUNTRY" ;;
  }

  dimension: heap_device_type {
    type: string
    sql: ${TABLE}."HEAP_DEVICE_TYPE" ;;
  }

  dimension: heap_domain {
    type: string
    sql: ${TABLE}."HEAP_DOMAIN" ;;
  }

  dimension: heap_domain_query {
    type: string
    sql: ${TABLE}."HEAP_DOMAIN_QUERY" ;;
  }

  dimension: heap_event_id {
    type: number
    sql: ${TABLE}."HEAP_EVENT_ID" ;;
  }

  dimension: heap_ip {
    type: string
    sql: ${TABLE}."HEAP_IP" ;;
  }

  dimension: heap_landing_page {
    type: string
    sql: ${TABLE}."HEAP_LANDING_PAGE" ;;
  }

  dimension: heap_landing_page_query {
    type: string
    sql: ${TABLE}."HEAP_LANDING_PAGE_QUERY" ;;
  }

  dimension: heap_library {
    type: string
    sql: ${TABLE}."HEAP_LIBRARY" ;;
  }

  dimension: heap_operation_system {
    type: string
    sql: ${TABLE}."HEAP_OPERATION_SYSTEM" ;;
  }

  dimension: heap_page_hash {
    type: string
    sql: ${TABLE}."HEAP_PAGE_HASH" ;;
  }

  dimension: heap_page_path {
    type: string
    sql: ${TABLE}."HEAP_PAGE_PATH" ;;
  }

  dimension: heap_page_title {
    type: string
    sql: ${TABLE}."HEAP_PAGE_TITLE" ;;
  }

  dimension: heap_previous_page {
    type: string
    sql: ${TABLE}."HEAP_PREVIOUS_PAGE" ;;
  }

  dimension: heap_referrer {
    type: string
    sql: ${TABLE}."HEAP_REFERRER" ;;
  }

  dimension: heap_region {
    type: string
    sql: ${TABLE}."HEAP_REGION" ;;
  }

  dimension: heap_session_id {
    type: number
    sql: ${TABLE}."HEAP_SESSION_ID" ;;
  }

  dimension_group: heap_session_timestamp {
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
    sql: ${TABLE}."HEAP_SESSION_TIMESTAMP" ;;
  }

  dimension: heap_user_id {
    type: number
    sql: ${TABLE}."HEAP_USER_ID" ;;
  }

  dimension: heap_utm_campaign {
    type: string
    sql: ${TABLE}."HEAP_UTM_CAMPAIGN" ;;
  }

  dimension: heap_utm_content {
    type: string
    sql: ${TABLE}."HEAP_UTM_CONTENT" ;;
  }

  dimension: heap_utm_medium {
    type: string
    sql: ${TABLE}."HEAP_UTM_MEDIUM" ;;
  }

  dimension: heap_utm_source {
    type: string
    sql: ${TABLE}."HEAP_UTM_SOURCE" ;;
  }

  dimension: heap_utm_term {
    type: string
    sql: ${TABLE}."HEAP_UTM_TERM" ;;
  }

  dimension: parameter_call_checkbox {
    type: string
    sql: ${TABLE}."PARAMETER_CALL_CHECKBOX" ;;
  }

  dimension: parameter_campaign_name {
    type: string
    sql: ${TABLE}."PARAMETER_CAMPAIGN_NAME" ;;
  }

  dimension: parameter_category {
    type: string
    sql: ${TABLE}."PARAMETER_CATEGORY" ;;
  }

  dimension: parameter_company_name {
    type: string
    sql: ${TABLE}."PARAMETER_COMPANY_NAME" ;;
  }

  dimension: parameter_company_website {
    type: string
    sql: ${TABLE}."PARAMETER_COMPANY_WEBSITE" ;;
  }

  dimension: parameter_contract_type {
    type: string
    sql: ${TABLE}."PARAMETER_CONTRACT_TYPE" ;;
  }

  dimension: parameter_countries {
    type: string
    sql: ${TABLE}."PARAMETER_COUNTRIES" ;;
  }

  dimension: parameter_country {
    type: string
    sql: ${TABLE}."PARAMETER_COUNTRY" ;;
  }

  dimension: parameter_country_2 {
    type: string
    sql: ${TABLE}."PARAMETER_COUNTRY_2" ;;
  }

  dimension: parameter_country_3 {
    type: string
    sql: ${TABLE}."PARAMETER_COUNTRY_3" ;;
  }

  dimension: parameter_error {
    type: string
    sql: ${TABLE}."PARAMETER_ERROR" ;;
  }

  dimension: parameter_event_action {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_ACTION" ;;
  }

  dimension: parameter_event_area {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_AREA" ;;
  }

  dimension: parameter_event_category {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_CATEGORY" ;;
  }

  dimension: parameter_event_product {
    type: string
    sql: ${TABLE}."PARAMETER_EVENT_PRODUCT" ;;
  }

  dimension: parameter_following_slide {
    type: string
    sql: ${TABLE}."PARAMETER_FOLLOWING_SLIDE" ;;
  }

  dimension: parameter_hashed_email {
    type: string
    sql: ${TABLE}."PARAMETER_HASHED_EMAIL" ;;
  }

  dimension: parameter_menu_button {
    type: string
    sql: ${TABLE}."PARAMETER_MENU_BUTTON" ;;
  }

  dimension: parameter_menu_dropdown {
    type: string
    sql: ${TABLE}."PARAMETER_MENU_DROPDOWN" ;;
  }

  dimension: parameter_organization_id {
    type: string
    sql: ${TABLE}."PARAMETER_ORGANIZATION_ID" ;;
  }

  dimension: parameter_partner_name {
    type: string
    sql: ${TABLE}."PARAMETER_PARTNER_NAME" ;;
  }

  dimension: parameter_payroll_tool {
    type: string
    sql: ${TABLE}."PARAMETER_PAYROLL_TOOL" ;;
  }

  dimension: parameter_phone_number {
    type: string
    sql: ${TABLE}."PARAMETER_PHONE_NUMBER" ;;
  }

  dimension: parameter_plugin {
    type: string
    sql: ${TABLE}."PARAMETER_PLUGIN" ;;
  }

  dimension: parameter_previous_slide {
    type: string
    sql: ${TABLE}."PARAMETER_PREVIOUS_SLIDE" ;;
  }

  dimension: parameter_product_request {
    type: string
    sql: ${TABLE}."PARAMETER_PRODUCT_REQUEST" ;;
  }

  dimension: parameter_salary {
    type: string
    sql: ${TABLE}."PARAMETER_SALARY" ;;
  }

  dimension: parameter_skill_level {
    type: string
    sql: ${TABLE}."PARAMETER_SKILL_LEVEL" ;;
  }

  dimension: parameter_slide_name {
    type: string
    sql: ${TABLE}."PARAMETER_SLIDE_NAME" ;;
  }

  dimension: parameter_social {
    type: string
    sql: ${TABLE}."PARAMETER_SOCIAL" ;;
  }

  dimension: parameter_toggle {
    type: string
    sql: ${TABLE}."PARAMETER_TOGGLE" ;;
  }

  dimension: parameter_type_profile {
    type: string
    sql: ${TABLE}."PARAMETER_TYPE_PROFILE" ;;
  }

  dimension: parameter_work_email {
    type: string
    sql: ${TABLE}."PARAMETER_WORK_EMAIL" ;;
  }

  dimension: events {
    type: string
    sql: case when ${event_name} = 'Web - Form - EOR Comparison tool - Compare' then 'EOR Comparison Tools'
              when ${event_name} = 'Web - Form - Salary Insights - Search' then 'Salary Insights'
              when ${event_name} = 'Web - Click - Take Home Calculator - Calculate' then 'Take Home Calculator'
              when ${event_name} = 'Web - Click - Employee Cost Calculator v2 - Calculate' then 'Employee Cost Calculator 2.0'
              when ${event_name} = 'Web - Form - Employee Cost Calculator - Calculate' then 'Employee Cost Calculator'
              when ${event_name} = 'App - View - Whats New - Slide visualised' then 'Whats New - Slide visualised'
              when ${event_name} = 'App - Click - Whats New - Show me' then 'Whats New - Show me'
              when ${event_name} = 'App - View - Upselling - Slide visualised' then 'Upselling cards - Slide visualised'
              when ${event_name} = 'App - Click - Upselling - Show me' then 'Upselling cards - Show me'
              when ${event_name} = 'App - View - Banner - Visualised' then 'Banners - Visualised'
              when ${event_name} = 'App - Click - Banner - Learn more' then 'Banners - Learn more'
              when ${event_name} = 'Web - Click - Benefits Tool - View Benefits' then 'Benefits tool'
              end;;
  }

  dimension: upselling_products_filter {
    type: string
    sql: case when ${event_name} in ('App - View - Upselling - Slide visualised','App - Click - Upselling - Show me') then ${parameter_slide_name}
              end;;
  }

  dimension: whats_new_products_filter {
    type: string
    sql: case when ${event_name} in ('App - View - Whats New - Slide visualised','App - Click - Whats New - Show me') then ${parameter_slide_name}
      end;;
  }

  dimension: full_width_banners_products_filter {
    type: string
    sql: case when ${event_name} in ('App - View - Banner - Visualised','App - Click - Banner - Learn more') then ${parameter_slide_name}
      end;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [event_name]
  }

  measure: upselling_cards_visualisations {
    label: "Upselling cards - Visualisations"
    type: count_distinct
    sql: case when ${event_name} = 'App - View - Upselling - Slide visualised' then ${heap_event_id} end ;;
  }

  measure: upselling_cards_clicks {
    label: "Upselling cards - Show me clicks"
    type: count_distinct
    sql: case when ${event_name} = 'App - Click - Upselling - Show me' then ${heap_event_id} end;;
  }

  measure: upselling_cards_conversions {
    label: "Upselling cards - Conversions"
    type: number
    value_format: "0.00%"
    sql: ${upselling_cards_clicks} / nullif(${upselling_cards_visualisations},0) ;;
  }

  measure: whats_new_visualisations {
    label: "What's new - Visualisations"
    type: count_distinct
    sql: case when ${event_name} = 'App - View - Whats New - Slide visualised' then ${heap_event_id} end ;;
  }

  measure: whats_new_clicks {
    label: "What's new - Show me clicks"
    type: count_distinct
    sql: case when ${event_name} = 'App - Click - Whats New - Show me' then ${heap_event_id} end;;
  }

  measure: whats_new_conversions {
    label: "What's new - Conversions"
    type: number
    value_format: "0.00%"
    sql: ${whats_new_clicks} / nullif(${whats_new_visualisations},0) ;;
  }

  measure: full_width_banners_visualisations {
    label: "Full Width Banners - Visualisations"
    type: count_distinct
    sql: case when ${event_name} = 'App - View - Banner - Visualised' then ${heap_event_id} end ;;
  }

  measure: full_width_banners_clicks {
    label: "Full Width Banners - Show me clicks"
    type: count_distinct
    sql: case when ${event_name} = 'App - Click - Banner - Learn more' then ${heap_event_id} end;;
  }

  measure: full_width_banners_conversions {
    label: "Full Width Banners - Conversions"
    type: number
    value_format: "0.00%"
    sql: ${full_width_banners_clicks} / nullif(${full_width_banners_visualisations},0) ;;
  }
}

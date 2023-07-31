view: salesforce_opportunities {
  sql_table_name: "DBT_MARKETING"."SALESFORCE_OPPORTUNITIES"
    ;;

  dimension: account_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: is_won {
    type: yesno
    sql: ${TABLE}."IS_WON" ;;
  }

  dimension_group: opportunity_close {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OPPORTUNITY_CLOSE_DATE" ;;
  }

  dimension_group: opportunity_created {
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
    sql: ${TABLE}."OPPORTUNITY_CREATED_AT" ;;
  }

  dimension_group: first_demo {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_DEMO_DATE" ;;
  }


  dimension_group: sales_qualified {
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SALES_QUALIFIED_DATE" ;;
  }

  dimension: organization_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: forecasting_category {
    type: string
    sql: ${TABLE}."FORECASTING_CATEGORY" ;;
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: opportunity_type {
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: opportunity_lead_source {
    type: string
    sql: ${TABLE}."OPPORTUNITY_LEAD_SOURCE" ;;
  }

  dimension: lost_reason {
    type: string
    sql: ${TABLE}."LOST_REASON" ;;
  }

  dimension: is_created_from_prospect {
    type: yesno
    sql: ${TABLE}."IS_CREATED_FROM_PROSPECT" ;;
  }

  dimension: lost_sub_reason {
    type: string
    sql: ${TABLE}."LOST_SUB_REASON" ;;
  }

  dimension: loss_detail {
    type: string
    sql: ${TABLE}."LOSS_DETAIL" ;;
  }


  dimension: account_billing_country_name {
    label: "Account Billing Country"
    type: string
    sql: ${TABLE}."ACCOUNT_BILLING_COUNTRY_NAME" ;;
  }


  dimension: product_code_list {
    group_label: "Opportunity Products"
    description: "List of products that are related to opportunity"
    type: string
    sql: ${TABLE}."PRODUCT_CODE_LIST" ;;
  }

  dimension: is_multiple_product {
    group_label: "Opportunity Products"
    description: "Distinct count of products related to opportunity. True if multiple different products are related to opportunity."
    type: yesno
    sql: CONTAINS(${TABLE}."PRODUCT_CODE_LIST", '|') ;;
  }

  dimension: eor_quantity {
    group_label: "Opportunity Products"
    label: "# EOR Products"
    description: "Count of EOR products related to opportunity"
    type: number
    sql: ${TABLE}."EOR_QUANTITY" ;;
  }

  dimension: ic_quantity {
    group_label: "Opportunity Products"
    label: "# IC Products"
    description: "Count of IC products related to opportunity"
    type: number
    sql: ${TABLE}."IC_QUANTITY" ;;
  }

  dimension: gp_quantity {
    group_label: "Opportunity Products"
    label: "# GP Products"
    description: "Count of GP products related to opportunity"
    type: number
    sql: ${TABLE}."GP_QUANTITY" ;;
  }

  dimension: shd_quantity {
    group_label: "Opportunity Products"
    label: "# SHD Products"
    description: "Count of SHD products related to opportunity"
    type: number
    sql: ${TABLE}."SHD_QUANTITY" ;;
  }

  dimension: dhr_quantity {
    group_label: "Opportunity Products"
    label: "# DHR Products"
    description: "Count of DHR products related to opportunity"
    type: number
    sql: ${TABLE}."DHR_QUANTITY" ;;
  }

  dimension: opportunity_owner_id_account_creation {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID_ACCOUNT_CREATION" ;;
  }

  dimension: opportunity_main_contact_id_account_creation {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_MAIN_CONTACT_ID_ACCOUNT_CREATION" ;;
  }

  dimension: opportunity_sdr_owner_id_account_creation {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID_ACCOUNT_CREATION" ;;
  }

  dimension: opportunity_owner_country {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_owner_id {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: opportunity_owner_manager {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_MANAGER" ;;
  }

  dimension: opportunity_owner_name {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_NAME" ;;
  }

  dimension: opportunity_owner_region {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION" ;;
  }

  dimension: opportunity_owner_sales_lead {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SALES_LEAD" ;;
  }

  dimension: opportunity_owner_segment {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_owner_sub_region {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_owner_team {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TEAM" ;;
  }

  dimension: opportunity_owner_title {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_TITLE" ;;
  }

  dimension: opportunity_owner_role {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ROLE" ;;
  }

  dimension: opportunity_owner_deel_department {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_DEEL_DEPARTMENT" ;;
  }

  dimension: opportunity_owner_seniority_level {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SENIORITY_LEVEL" ;;
  }

  dimension: opportunity_owner_is_manager {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_IS_MANAGER" ;;
  }

  dimension: opportunity_owner_products {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_PRODUCTS" ;;
  }

  dimension: opportunity_owner_region_tier {
    group_label: "Opportunity Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION_TIER" ;;
  }

  dimension: opportunity_sdr_owner_country {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_COUNTRY" ;;
  }

  dimension: opportunity_sdr_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID" ;;
  }

  dimension: opportunity_sdr_owner_name {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_NAME" ;;
  }

  dimension: opportunity_sdr_owner_region {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_REGION" ;;
  }

  dimension: opportunity_sdr_owner_sales_lead {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SALES_LEAD" ;;
  }

  dimension: opportunity_sdr_owner_manager {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_MANAGER" ;;
  }

  dimension: opportunity_sdr_owner_segment {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SEGMENT" ;;
  }

  dimension: opportunity_sdr_owner_sub_region {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_sdr_owner_team {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TEAM" ;;
  }

  dimension: opportunity_sdr_owner_title {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_TITLE" ;;
  }

  dimension: opportunity_sdr_owner_role {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ROLE" ;;
  }

  dimension: opportunity_sdr_owner_deel_department {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_DEEL_DEPARTMENT" ;;
  }

  dimension: opportunity_sdr_owner_seniority_level {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_SENIORITY_LEVEL" ;;
  }

  dimension: opportunity_sdr_owner_is_manager {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_IS_MANAGER" ;;
  }

  dimension: opportunity_sdr_owner_products {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_PRODUCTS" ;;
  }

  dimension: opportunity_sdr_owner_region_tier {
    group_label: "SDR Owner Details"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_REGION_TIER" ;;
  }

  dimension: stage_name {
    type: string
    sql: ${TABLE}."STAGE_NAME" ;;
  }

  dimension_group: sales_cycle{
    type: duration
    hidden: yes
    intervals: [day]
    sql_start: to_date(${TABLE}."OPPORTUNITY_CREATED_AT")  ;;
    sql_end: ${TABLE}."OPPORTUNITY_CLOSE_DATE";;
  }

  dimension: mtd_close_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" )  ;;
  }

  dimension: mtd_created_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CREATED_AT" )  ;;
  }


  ##########################
  #---DYNAMIC DIMENSIONS---#
  ##########################


  dimension: d_opportunity_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_opportunities.period_component %} = 'Day' then  to_char(${opportunity_created_date})
        when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${opportunity_created_month})
        when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${opportunity_created_quarter})
      end ;;
  }

  dimension: d_opportunity_close_date {
    group_label: "Dynamic Dimension"
    sql:
        case
          when {% parameter salesforce_opportunities.period_component %} = 'Day' then  to_char(${opportunity_close_date})
          when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${opportunity_close_month})
          when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${opportunity_close_quarter})
        end ;;
  }


  ################
  #---MEASURES---#
  ################

  measure: num_opportunities {
    type: count
    label: "# Opportunity"
    description: "Count of Opportunities created"
    group_label: "Counts"
    drill_fields: [drill_set*]
  }

  measure: num_closed_opportunities {
    type: count
    label: "# Closed Opportunity"
    description: "Count of Opportunities closed"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      stage_name: "Close%"]
  }

  measure: num_closed_won_opportunities {
    type: count
    label: "# Closed Won Opportunity"
    description: "Count of Opportunities closed as Won"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      is_won: "Yes"]
  }

  measure: num_opportunities_mtd {
    type: count
    label: "# Opportunity MtD"
    description: "Count of Opportunities created, month to date"
    group_label: "Counts"
    filters: [mtd_created_flag: "Yes"]
    drill_fields: [drill_set*]
  }

  measure: num_closed_opportunities_mtd {
    type: count
    label: "# Closed Opportunity MtD"
    description: "Count of Opportunities closed, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      mtd_close_flag: "Yes",
      stage_name: "Close%"]
  }

  measure: num_closed_won_opportunities_mtd {
    type: count
    label: "# Closed Won Opportunity MtD"
    description: "Count of Opportunities closed as Won, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      is_won: "Yes",
      mtd_close_flag: "Yes",
      stage_name: "Closed Won"]
  }

  measure: num_sales_qualified_opportunities {
    type: count
    label: "# SQO"
    description: "Count of sales qualified Opportunities"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [
      sales_qualified_date: "-NULL"
      ]
  }

  measure: sum_ic_product {
    group_label: "Counts"
    label: "Sum of IC Products"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: ${TABLE}."IC_QUANTITY" ;;
    drill_fields: [drill_set*]
  }
  measure: sum_ic_product_mtd {
    group_label: "Counts"
    label: "Sum of IC Products MtD"
    type: sum
    #description: "The total number of expected ICs, given for each opportunity at creation time"
    sql: case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CREATED_AT" )
      then ${TABLE}."IC_QUANTITY" end ;;
    drill_fields: [drill_set*]
  }

  measure: sum_eor_product {
    group_label: "Counts"
    type: sum
    label: "Sum of EOR Products"
    #description: "The total number of expected EORs, given for each opportunity at creation time"
    sql: ${TABLE}."EOR_QUANTITY" ;;
    drill_fields: [drill_set*]
  }

  measure: sum_eor_product_mtd {
    group_label: "Counts"
    label: "Sum of EOR Products MtD"
    type: sum
    #description: "The total number of expected EORs, given for each opportunity at creation time"
    sql: case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CREATED_AT" )
      then ${TABLE}."EOR_QUANTITY" end ;;
    drill_fields: [drill_set*]
  }

  measure: avg_sales_cycle_days {
    group_label: "Averages"
    description: "Average Number of days between Opp Created Date and Opp Closed Date "
    type: average
    #precision: 2
    value_format: "#.##"
    sql: ${days_sales_cycle} ;;
    drill_fields: [drill_set*]
  }

  measure: avg_sales_cycle_days_mtd {
    group_label: "Averages"
    description: "Average Number of days between Opp Created Date and Opp Closed Date Month to Date"
    type: average
    #precision: 2
    value_format: "#.##"
    sql:
      case when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" )
            then ${days_sales_cycle} end ;;
    drill_fields: [drill_set*]
  }

  measure: num_opportunities_created_from_prospects {
    label: "# Opps Created From Prospect"
    group_label: "Counts"
    type: count
    filters: [is_created_from_prospect: "Yes"]
  }

  measure: num_opportunities_created_from_scratch {
    label: "# Opps Created From Scratch"
    group_label: "Counts"
    type: count
    filters: [is_created_from_prospect: "No"]
  }

  measure: perc_created_from_prospects {
    label: "% Opps Created From Prospect"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opportunities_created_from_prospects} / nullif(${num_opportunities}, 0) ;;
    value_format_name: percent_1
  }

  measure: perc_created_from_scratch {
    label: "% Opps Created From Scratch"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opportunities_created_from_scratch} / nullif(${num_opportunities}, 0) ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  set: drill_set {
    fields: [organization_id, opportunity_name, opportunity_created_date, opportunity_close_date, opportunity_owner_name, stage_name, opportunity_sdr_owner_name]
  }

  ########################
  #---DYNAMIC MEASURES---#
  ########################


  measure: d_avg_sales_cycle_days {
    type: average
    group_label: "Dynamic Measures"
    value_format: "#.##"
    sql:
     {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        case
          when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE") then ${days_sales_cycle}
        end
      {% else %}
        ${days_sales_cycle}
      {% endif %};;
    drill_fields: [organization_id, opportunity_name, opportunity_created_date, opportunity_close_date, days_sales_cycle, stage_name, opportunity_owner_name]
  }

  measure: d_closed {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_opportunities_mtd}
      {% else %}
        ${num_closed_opportunities}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_closed_won {
    type: number
    group_label: "Dynamic Measures"
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_opportunities_mtd}
      {% else %}
        ${num_closed_won_opportunities}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_created_opps {
    type: number
    group_label: "Dynamic Measures"
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_opportunities_mtd}
      {% else %}
        ${num_opportunities}
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_avg_IC_product {
    type: average
    group_label: "Dynamic Measures"
    value_format_name: decimal_1
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        case
          when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" ) then ${TABLE}."IC_QUANTITY"
        end
      {% else %}
        ${TABLE}."IC_QUANTITY"
      {% endif %};;
    drill_fields: [drill_set*]
  }

  measure: d_avg_EOR_product {
    type: average
    group_label: "Dynamic Measures"
    value_format_name: decimal_1
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        case
          when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."OPPORTUNITY_CLOSE_DATE" ) then ${TABLE}."EOR_QUANTITY"
        end
      {% else %}
        ${TABLE}."EOR_QUANTITY"
      {% endif %};;
    drill_fields: [drill_set*]
  }


  ########################
  #---   PARAMETERS   ---#
  ########################

  parameter: opportunity_rollup {
    group_label: "Parameters"
    hidden: yes
    type: string
    allowed_value: {label: "Sales Leader" value: "SalesLeader"}
    allowed_value: {label: "Region" value: "Region"}
    allowed_value: {label: "Segment" value: "Segment"}
  }

  parameter: sdr_rollup {
    group_label: "Parameters"
    hidden: yes
    type: string
    allowed_value: {label: "Sales Leader" value: "SalesLeader"}
    allowed_value: {label: "Region" value: "Region"}
    allowed_value: {label: "Segment" value: "Segment"}
  }

  parameter: metric_aggregation_level {
    group_label: "Parameters"
    type: unquoted
    allowed_value: {label: "Full Month" value: "TotalMonth"}
    allowed_value: {label: "Month to Date" value: "MTD"}
  }

  parameter: period_component {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Day" value: "Day"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }



## ------------------ Pipeline Coverage Filters  ------------------ ##
  #########################
  #---   USER FILTERS  ---#
  #########################

  #filter: first_period_filter {
  #  view_label: "_PoP"
  #  group_label: "Arbitrary Period Comparisons"
  #  description: "Choose the first date range to compare against."
  #  type: date
  #}

  #filter: second_period_filter {
  #  view_label: "_PoP"
  #  group_label: "Arbitrary Period Comparisons"
  #  description: "Choose the second date range to compare to."
  #  type: date
  #}

  set: opportunities_dimensions {
    fields: [
      opportunity_close_raw,
      opportunity_close_date,
      opportunity_close_week,
      opportunity_close_month,
      opportunity_close_quarter,
      opportunity_close_year,
      opportunity_created_raw,
      opportunity_created_time,
      opportunity_created_date,
      opportunity_created_week,
      opportunity_created_month,
      opportunity_created_quarter,
      opportunity_created_year,
      first_demo_date,
      first_demo_week,
      first_demo_month,
      first_demo_quarter,
      first_demo_year,
      sales_qualified_date,
      sales_qualified_day_of_month,
      sales_qualified_week,
      sales_qualified_month,
      sales_qualified_quarter,
      sales_qualified_year,
      account_id,
      is_won,
      organization_id,
      opportunity_id,
      opportunity_name,
      opportunity_type,
      opportunity_lead_source,
      lost_reason,
      is_created_from_prospect,
      lost_sub_reason,
      account_billing_country_name,
      product_code_list,
      is_multiple_product,
      opportunity_owner_id,
      stage_name,
      d_opportunity_created_date,
      d_opportunity_close_date,
      period_component,
      forecasting_category
      ]
  }

}

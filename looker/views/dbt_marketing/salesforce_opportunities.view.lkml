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

  dimension_group: first_invoice {
    type: time
    description: "Date of the opportunity's first invoice, according to Salesforce"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_INVOICE_DATE" ;;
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

  dimension_group: min_pre_qualification {
    type: time
    description: "The date when the opportunity first entered the Pre Qualification stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MIN_PRE_QUALIFICATION_DATE" ;;
  }

  dimension_group: min_proposal_negotiation {
    type: time
    description: "The date when the opportunity first entered the Proposal/Negotiation stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MIN_PROPOSAL_NEGOTIATION_DATE" ;;
  }

  dimension_group: min_onboarding {
    type: time
    description: "The date when the opportunity first entered the Onboarding stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MIN_ONBOARDING_DATE" ;;
  }

  dimension_group: min_mutual_agreement {
    type: time
    description: "The date when the opportunity first entered the Mutual Agreement stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MIN_MUTUAL_AGREEMENT_DATE" ;;
  }

  dimension_group: min_interest {
    type: time
    description: "The date when the opportunity first entered the Interest stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MIN_INTEREST_DATE" ;;
  }

  dimension_group: min_evaluation {
    type: time
    description: "The date when the opportunity first entered the Evaluation stage"
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."MIN_EVALUATION_DATE" ;;
  }

  dimension: forecasting_category {
    type: string
    sql: ${TABLE}."FORECASTING_CATEGORY" ;;
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ value }}/view"
    }
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ opportunity_id }}/view"
    }
  }

  dimension: opportunity_type {
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE" ;;
  }

  dimension: num_days_since_last_stage_change {
    type: number
    label: "# Days Since Last Stage Change"
    description: "Number of days the opportunity has been in the current stage"
    sql: ${TABLE}."NUM_DAYS_SINCE_LAST_STAGE_CHANGE" ;;
  }


  dimension: opportunity_lead_source {
    type: string
    sql: ${TABLE}."OPPORTUNITY_LEAD_SOURCE" ;;
  }

  dimension: qualifying_source_category {
    description: "This value is set by Rev Ops team. It uses qualifying_source_category_c field on opportunity object of salesforce"
    type: string
    sql: ${TABLE}."QUALIFYING_SOURCE_CATEGORY" ;;
  }

  dimension: lost_reason {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."LOST_REASON" ;;
  }

  dimension: is_created_from_prospect {
    type: yesno
    sql: ${TABLE}."IS_CREATED_FROM_PROSPECT" ;;
  }

  dimension: lost_sub_reason {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."LOST_SUB_REASON" ;;
  }

  dimension: loss_detail {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."LOSS_DETAIL" ;;
  }

  dimension: main_challenge {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."MAIN_CHALLENGE" ;;
  }

  dimension: main_value {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."MAIN_VALUE" ;;
  }

  dimension: competitor {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."COMPETITOR" ;;
  }

  dimension: competitor_detail {
    group_label: "Loss Reason/Details"
    type: string
    sql: ${TABLE}."COMPETITOR_DETAIL" ;;
  }

  dimension: product_code_list {
    group_label: "Opportunity Products"
    description: "List of products that are related to opportunity"
    type: string
    sql: ${TABLE}."PRODUCT_CODE_LIST" ;;
  }

  dimension: is_multiple_product {
    group_label: "Opportunity Products"
    description: "True if the opportunity has more than one product code (e.g. EOR + GP)."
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

  dimension: opportunity_owner_id_opportunity_creation {
    label: "Opportunity Owner ID - Opportunity Creation"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID_OPPORTUNITY_CREATION" ;;
  }

  dimension: opportunity_owner_id {
    label: "Opportunity Owner ID - Current"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_ID" ;;
  }

  dimension: deal_size {
    group_label: "ARR/Forecasts"
    description: "Total Expected MRR for the opportunity"
    type: number
    sql:${TABLE}."EXPECTED_MRR" ;;
    value_format_name: usd
  }

  dimension: deal_size_tier {
    type: string
    group_label: "ARR/Forecasts"
    sql: case when ${deal_size} < 500 then '< $500'
          when ${deal_size} < 1000 then '$500 - $1000'
          when ${deal_size} < 2000 then '$1000 - $2000'
          when ${deal_size} < 3000 then '$2000 - $3000'
          when ${deal_size} < 5000 then '$3000 - $5000'
          else '> $5000'
          end;;
  }

  dimension: avg_pre_qualification_fields_populated {
    description: "Average number of fields populated during onboarding"
    label: "% Pre-Qualification Fields Populated"
    type: number
    sql: ${TABLE}."NUM_PRE_QUALIFICATION_FIELDS_POPULATED" / 5 ;;
    value_format_name: percent_0
  }


  dimension: opportunity_main_contact_id_opportunity_creation {
    label: "Opportunity Main Contact ID - Opportunity Creation"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_MAIN_CONTACT_ID_OPPORTUNITY_CREATION" ;;
  }

  dimension: opportunity_sdr_owner_id_opportunity_creation {
    label: "Opportunity SDR Owner ID - Opportunity Creation"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID_OPPORTUNITY_CREATION" ;;
  }

  dimension: opportunity_sdr_owner_id {
    label: "Opportunity SDR Owner ID - Current"
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_SDR_OWNER_ID" ;;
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

  dimension: mtd_sales_qualified_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."SALES_QUALIFIED_DATE" )  ;;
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

  dimension: d_opportunity_sales_qualified_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_opportunities.period_component %} = 'Day' then  to_char(${sales_qualified_date})
        when {% parameter salesforce_opportunities.period_component %} = 'Month' then to_char(${sales_qualified_month})
        when {% parameter salesforce_opportunities.period_component %} = 'Quarter' then to_char(${sales_qualified_quarter})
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

  measure: num_closed_lost_opportunities {
    type: count
    label: "# Closed Lost Opportunity"
    description: "Count of Opportunities closed as Lost"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [opportunity_close_date: "-NULL",
      stage_name: "Closed Lost"]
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

  measure: num_sales_qualified_opportunities_mtd {
    type: count
    label: "# SQO MtD"
    description: "Count of sales qualified Opportunities, month to date"
    group_label: "Counts"
    drill_fields: [drill_set*]
    filters: [
      sales_qualified_date: "-NULL",
      mtd_sales_qualified_flag: "Yes"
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

  measure: win_ratio {
    label: "Win Ratio %"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_closed_won_opportunities} / nullif(${num_closed_opportunities}, 0) ;;
    value_format_name: percent_1
  }

  measure: expected_mrr {
    label: "Expected MRR"
    group_label: "ARR/Forecasts"
    type: sum
    sql:${TABLE}."EXPECTED_MRR" ;;
    value_format_name: usd
  }

  measure: pipeline_arr_generated {
    label: "Pipeline ARR Generated $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
    group_label: "ARR/Forecasts"
    type: sum
    sql: ${TABLE}."PIPELINE_ARR_GENERATED" ;;
    value_format_name: usd_0
  }

  measure: pipeline_arr_open{
    label: "Pipeline ARR $ Open"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
    group_label: "ARR/Forecasts"
    type: sum
    sql: ${TABLE}."PIPELINE_ARR_OPEN" ;;
    value_format_name: usd_0
  }

  measure: closed_won_arr_forecast{
    label: "Closed Won ARR $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
    group_label: "ARR/Forecasts"
    type: sum
    sql: ${TABLE}."CLOSED_WON_ARR_FORECAST" ;;
    value_format_name: usd_0
  }

  measure: closed_lost_arr_forecast{
    label: "Closed Lost ARR $"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Lost opportunities"
    group_label: "ARR/Forecasts"
    type: sum
    sql: ${TABLE}."CLOSED_LOST_ARR_FORECAST" ;;
    value_format_name: usd_0
  }

  measure: realized_revenue {
    label: "Realized Revenue $"
    group_label: "ARR/Forecasts"
    type: sum
    sql: ${TABLE}."REALIZED_REVENUE" ;;
    value_format_name: usd_0
  }

  measure: estimated_sqo_arr_forecast {
    label: "Estimated ARR Forecast $"
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
    group_label: "ARR/Forecasts"
    type: sum
    sql: ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" ;;
    value_format_name: usd_0
  }

  measure: arr_fulfillment_ratio {
    label: "ARR Fulfillment %"
    group_label: "ARR/Forecasts"
    type: number
    sql: 1.0 * ${realized_revenue} / nullif(${closed_won_arr_forecast}, 0) ;;
    value_format_name: percent_1
  }

  measure: avg_closed_won_arr_forecast{
    label: "Average ARR Forecast $"
    group_label: "ARR/Forecasts"
    type: number
    sql: 1.0 * ${closed_won_arr_forecast} / nullif(${num_closed_won_opportunities}, 0) ;;
    value_format_name: usd_0
  }

  set: drill_set {
    fields: [opportunity_name, opportunity_created_date, sales_qualified_date, opportunity_close_date, opportunity_owner_id, stage_name, opportunity_sdr_owner_id]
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
    drill_fields: [opportunity_name, opportunity_created_date, opportunity_close_date, days_sales_cycle, stage_name, opportunity_owner_id]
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

  measure: d_sqo {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if  metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_qualified_opportunities_mtd}
      {% else %}
        ${num_sales_qualified_opportunities}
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

  ############################
  #--FUNNEL STEPS DATE DIFF--#
  ############################

  measure: creation_to_sqo_date_diff {
    group_label: "Funnel Steps Date Diffs"
    label: "Opp Creation to SQO day diff"
    description: "Average number of days between Opportunity Creation and Sales Qualified Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${opportunity_created_date}, ${sales_qualified_date}) ;;
  }

  measure: sqo_to_closed_date_diff {
    group_label: "Funnel Steps Date Diffs"
    label: "SQO to Opp Closed day diff"
    description: "Average number of days between Sales Qualified and Opportunity Close Date."
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${sales_qualified_date}, ${opportunity_close_date}) ;;
  }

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
      opportunity_id,
      opportunity_name,
      opportunity_type,
      opportunity_lead_source,
      qualifying_source_category,
      lost_reason,
      is_created_from_prospect,
      lost_sub_reason,
      main_challenge,
      main_value,
      competitor,
      competitor_detail,
      product_code_list,
      is_multiple_product,
      opportunity_owner_id,
      stage_name,
      d_opportunity_created_date,
      d_opportunity_close_date,
      period_component,
      forecasting_category,
      loss_detail,
      avg_pre_qualification_fields_populated
      ]
  }

}

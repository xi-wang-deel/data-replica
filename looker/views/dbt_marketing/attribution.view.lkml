view: attribution {
  sql_table_name: "DBT_MARKETING"."ATTRIBUTION"
    ;;

  dimension: lead_source {
    type: string
    sql: ${TABLE}."LEAD_SOURCE" ;;
  }

  dimension: lead_source_details {
    type: string
    sql: ${TABLE}."LEAD_SOURCE_DETAILS" ;;
  }

  dimension: touchpoint_source {
    type: string
    sql: ${TABLE}."TOUCHPOINT_SOURCE" ;;
  }

  dimension: touchpoint_category {
    type: string
    sql: ${TABLE}."TOUCHPOINT_CATEGORY" ;;
  }

  dimension: opportunity_even_touch_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."OPPORTUNITY_EVEN_TOUCH_MULTIPLIER" ;;
  }

  dimension: opportunity_fifty_fifty_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."OPPORTUNITY_FIFTY_FIFTY_MULTIPLIER" ;;
  }

  dimension: opportunity_first_touch_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."OPPORTUNITY_FIRST_TOUCH_MULTIPLIER" ;;
  }

  dimension: opportunity_last_touch_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."OPPORTUNITY_LAST_TOUCH_MULTIPLIER" ;;
  }

  dimension: opportunity_position_decay_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."OPPORTUNITY_POSITION_DECAY_MULTIPLIER" ;;
  }

  dimension: prospect_even_touch_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."PROSPECT_EVEN_TOUCH_MULTIPLIER" ;;
  }

  dimension: prospect_fifty_fifty_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."PROSPECT_FIFTY_FIFTY_MULTIPLIER" ;;
  }

  dimension: prospect_first_touch_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."PROSPECT_FIRST_TOUCH_MULTIPLIER" ;;
  }

  dimension: prospect_last_touch_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."PROSPECT_LAST_TOUCH_MULTIPLIER" ;;
  }

  dimension: prospect_position_decay_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}."PROSPECT_POSITION_DECAY_MULTIPLIER" ;;
  }

  dimension: mtd_prospect_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."PROSPECT_CREATED_AT" )  ;;
  }

  dimension: mtd_mql_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} = 'action' then CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} = 'funnel' ${TABLE}."PROSPECT_CREATED_AT" end )  ;;
  }

  dimension: mtd_swl_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} = 'action' then CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} = 'funnel' ${TABLE}."PROSPECT_CREATED_AT" end  )  ;;
  }

  dimension: mtd_demo_booked_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} = 'action' then CAST(${TABLE}."FIRST_DEMO_DATE" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} = 'funnel' ${TABLE}."PROSPECT_CREATED_AT" end  )  ;;
  }

  dimension: mtd_sqo_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} = 'action' then CAST(${TABLE}."SALES_QUALIFIED_DATE" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} = 'funnel' ${TABLE}."PROSPECT_CREATED_AT" end  )  ;;
  }

  dimension: mtd_closed_won_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', case when {% parameter date_approach %} = 'action' then CAST(${TABLE}."OPPORTUNITY_CLOSE_DATE" AS TIMESTAMP_NTZ)
                                                                      when {% parameter date_approach %} = 'funnel' ${TABLE}."PROSPECT_CREATED_AT" end  )  ;;
  }

  #########
  #--IDS--#
  #########

  dimension: touchpoint_id {
    primary_key: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}."TOUCHPOINT_ID" ;;
  }

  dimension: surrogate_campaign_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."SURROGATE_CAMPAIGN_ID" ;;
  }

  dimension: prospect_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PROSPECT_ID" ;;
  }

  dimension: heap_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."HEAP_ID" ;;
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  ################
  #--TIMESTAMPS--#
  ################

  dimension_group: prospect_created {
    view_label: "Milestones"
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
    sql: ${TABLE}."PROSPECT_CREATED_AT" ;;
  }

  dimension_group: marketing_qualified {
    view_label: "Milestones"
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
    sql: CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sales_working {
    view_label: "Milestones"
    type: time
    timeframes: [
      raw,
      time,
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SALES_WORKING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: demo_booked {
    view_label: "Milestones"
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
    view_label: "Milestones"
    description: "The time the prospect's furthest advanced opportunity reached Sales Qualified status, if it did"
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SALES_QUALIFIED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: opportunity_close {
    view_label: "Milestones"
    description: "The date when the prospect's furthest advanced opportunity was closed"
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."OPPORTUNITY_CLOSE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  ################
  #--PARAMETERS--#
  ################

  parameter: attribution_model {
    type: string
    allowed_value: {value: "First Touch"}
    allowed_value: {value: "Last Touch"}
    allowed_value: {value: "Even Touch"}
    allowed_value: {value: "50-50"}
    allowed_value: {value: "Position Decay"}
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
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }

  parameter: metric_selection {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Prospect" value: "prospect"}
    allowed_value: {label: "Marketing Qualified Prospects" value: "mql"}
    allowed_value: {label: "Sales Working Prospects" value: "swl"}
    allowed_value: {label: "Demo Booked" value: "demo_booked"}
    allowed_value: {label: "Sales Qualified Opportunity" value: "sqo"}
    allowed_value: {label: "Closed Won Opportunity" value: "closed_won"}
  }

  parameter: date_approach {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Action Date" value: "action"}
    allowed_value: {label: "Funnel Date" value: "funnel"}
  }

  ########################
  #--DYNAMIC DIMENSIONS--#
  ########################

  dimension: prospect_attribution_model {
    hidden: yes
    type: number
    sql: case when {% parameter attribution_model %} = 'First Touch' then ${prospect_first_touch_multiplier}
      when {% parameter attribution_model %} = 'Last Touch' then ${prospect_last_touch_multiplier}
      when {% parameter attribution_model %} = 'Even Touch' then ${prospect_even_touch_multiplier}
      when {% parameter attribution_model %} = '50-50' then ${prospect_fifty_fifty_multiplier}
      when {% parameter attribution_model %} = 'Position Decay' then ${prospect_position_decay_multiplier}
      when {% parameter attribution_model %} = 'No Breakdown' then null
      end
    ;;
  }

  dimension: opportunity_attribution_model {
    hidden: yes
    type: number
    sql: case when {% parameter attribution_model %} = 'First Touch' then ${opportunity_first_touch_multiplier}
      when {% parameter attribution_model %} = 'Last Touch' then ${opportunity_last_touch_multiplier}
      when {% parameter attribution_model %} = 'Even Touch' then ${opportunity_even_touch_multiplier}
      when {% parameter attribution_model %} = '50-50' then ${opportunity_fifty_fifty_multiplier}
      when {% parameter attribution_model %} = 'Position Decay' then ${opportunity_position_decay_multiplier}
      when {% parameter attribution_model %} = 'No Breakdown' then null
      end
    ;;
  }

  dimension: d_propect_created_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter period_component %} = 'Day' then  ${prospect_created_date}
        when {% parameter period_component %} = 'Week' then  ${prospect_created_week}
        when {% parameter period_component %} = 'Month' then ${prospect_created_month}
        when {% parameter period_component %} = 'Quarter' then ${prospect_created_quarter}
      end ;;
  }

  dimension: d_mql_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter period_component %} = 'Day' then  ${marketing_qualified_date}
        when {% parameter period_component %} = 'Week' then  ${marketing_qualified_week}
        when {% parameter period_component %} = 'Month' then ${marketing_qualified_month}
        when {% parameter period_component %} = 'Quarter' then ${marketing_qualified_quarter}
      end ;;
  }

  dimension: d_swl_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter period_component %} = 'Day' then  ${sales_working_date}
        when {% parameter period_component %} = 'Week' then  ${sales_working_week}
        when {% parameter period_component %} = 'Month' then ${sales_working_month}
        when {% parameter period_component %} = 'Quarter' then ${sales_working_quarter}
      end ;;
  }

  dimension: d_demo_booked_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter period_component %} = 'Day' then  ${demo_booked_date}
        when {% parameter period_component %} = 'Week' then  ${demo_booked_week}
        when {% parameter period_component %} = 'Month' then ${demo_booked_month}
        when {% parameter period_component %} = 'Quarter' then ${demo_booked_quarter}
      end ;;
  }

  dimension: d_sqo_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter period_component %} = 'Day' then  ${sales_qualified_date}
        when {% parameter period_component %} = 'Week' then  ${sales_qualified_week}
        when {% parameter period_component %} = 'Month' then ${sales_qualified_month}
        when {% parameter period_component %} = 'Quarter' then ${sales_qualified_quarter}
      end ;;
  }

  dimension: d_opp_closed_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter period_component %} = 'Day' then  ${opportunity_close_date}
        when {% parameter period_component %} = 'Week' then  ${opportunity_close_week}
        when {% parameter period_component %} = 'Month' then ${opportunity_close_month}
        when {% parameter period_component %} = 'Quarter' then ${opportunity_close_quarter}
      end ;;
  }

  dimension: d_all_dates {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter metric_selection %} = 'prospect' then ${d_propect_created_date}
        when {% parameter metric_selection %} = 'mql' then ${d_mql_date}
        when {% parameter metric_selection %} = 'swl' then ${d_swl_date}
        when {% parameter metric_selection %} = 'demo_booked' then ${d_demo_booked_date}
        when {% parameter metric_selection %} = 'sqo' then ${d_sqo_date}
        when {% parameter metric_selection %} = 'closed_won' then ${d_opp_closed_date}
      end ;;
  }

  ##############
  #--MEASURES--#
  ##############

  measure: count {
    type: count
    drill_fields: []
  }

  measure: num_prospects {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${prospect_attribution_model} ;;
    value_format_name: decimal_1
  }

  measure: num_marketing_qualified {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."MARKETING_QUALIFIED" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    }

  dimension_group: touched {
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
    sql: CAST(${TABLE}."TOUCHED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: num_sales_working {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."SALES_WORKING" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
  }

  measure: num_demo_booked {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."DEMO_BOOKED" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified {
    group_label: "Opportunity Conversions"
    type: sum
    sql: ${TABLE}."SALES_QUALIFIED" * ${opportunity_attribution_model} ;;
    value_format_name: decimal_1
  }

  measure: num_closed_won {
    group_label: "Opportunity Conversions"
    type: sum
    sql: ${TABLE}."CLOSED_WON" * ${opportunity_attribution_model} ;;
    value_format_name: decimal_1
  }

  measure: num_prospects_mtd {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    filters: [mtd_prospect_flag: "yes"]
  }

  measure: num_marketing_qualified_mtd {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."MARKETING_QUALIFIED" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    filters: [mtd_mql_flag: "yes"]
  }

  measure: num_sales_working_mtd {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."SALES_WORKING" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    filters: [mtd_swl_flag: "yes"]
  }

  measure: num_demo_booked_mtd {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."DEMO_BOOKED" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    filters: [mtd_demo_booked_flag: "yes"]
  }

  measure: num_sales_qualified_mtd {
    group_label: "Opportunity Conversions"
    type: sum
    sql: ${TABLE}."SALES_QUALIFIED" * ${opportunity_attribution_model} ;;
    value_format_name: decimal_1
    filters: [mtd_sqo_flag: "yes"]
  }

  measure: num_closed_won_mtd {
    group_label: "Opportunity Conversions"
    type: sum
    sql: ${TABLE}."CLOSED_WON" * ${opportunity_attribution_model} ;;
    value_format_name: decimal_1
    filters: [mtd_closed_won_flag: "yes"]
  }

  ######################
  #--DYNAMIC MEASURES--#
  ######################

  measure: d_num_prospects {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_prospects_mtd}
      {% else %}
        ${num_prospects}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_marketing_qualified {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_marketing_qualified_mtd}
      {% else %}
        ${num_marketing_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_sales_working {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_working_mtd}
      {% else %}
        ${num_sales_working}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_demo_booked {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_demo_booked_mtd}
      {% else %}
        ${num_demo_booked}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_sales_qualified {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_qualified_mtd}
      {% else %}
        ${num_sales_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_closed_won {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_mtd}
      {% else %}
        ${num_closed_won}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_all_metrics {
    type: number
    group_label: "Dynamic Measures"
    label_from_parameter: metric_selection
    sql:
      case
        when {% parameter metric_selection %} = 'prospect' then ${d_num_prospects}
        when {% parameter metric_selection %} = 'mql' then ${d_num_marketing_qualified}
        when {% parameter metric_selection %} = 'swl' then ${d_num_sales_working}
        when {% parameter metric_selection %} = 'demo_booked' then ${d_num_demo_booked}
        when {% parameter metric_selection %} = 'sqo' then ${d_num_sales_qualified}
        when {% parameter metric_selection %} = 'closed_won' then ${d_num_closed_won}
      end ;;
    value_format_name: decimal_1
  }

  ############
  #--RATIOS--#
  ############

  measure: prospect_created_to_mql {
    label: "% Prospects Created to MQL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_marketing_qualified} / nullif(${d_num_prospects}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_swl {
    label: "% MQL to SWL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_working} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: swl_to_demo_booked {
    label: "% SWL to Demo Booked"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_booked} / nullif(${d_num_sales_working}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_booked_to_sqo {
    label: "% Demo Booked to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_demo_booked}, 0) ;;
    value_format_name: percent_2
  }

  measure: sqo_to_closed_won {
    label: "% SQO to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_sales_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_sqo {
    label: "% MQL to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_closed_won {
    label: "% MQL to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }
}

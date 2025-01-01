view: horseman_subregion_sqo_targets {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.horseman_subregion_sqo_targets
    -- if prod -- analytics.marketing.horseman_subregion_sqo_targets
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'RAMAZAN_BASARAN' ;;
## Created date:03/08/24;;
## Updated date:03/08/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  # set: detail {
  #   fields: [sqo_new_logo_metric, mrr_new_logo_metric]
  # }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension_group: reporting {
    group_label: "Sales Targets"
    type: time
    timeframes: [
      date,
      month,
      month_name,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Calendar month of target"
  }

  parameter: target_metric_selection {
    type: string
    allowed_value: {
      label: "New Logo SQO"
      value: "sqo_new_logo"
    }
    allowed_value: {
      label: "New Logo eMRR"
      value: "mrr_new_logo"
    }
    allowed_value: {
      label: "Cross-Sell SQO"
      value: "sqo_cross_sell"
    }
    allowed_value: {
      label: "Cross-Sell eMRR"
      value: "mrr_cross_sell"
    }
    allowed_value: {
      label: "New Logo Revenue"
      value: "revenue_new_logo"
    }
    allowed_value: {
      label: "New Logo Organizations"
      value: "organizations_new_logo"
    }
    allowed_value: {
      label: "Cross-Sell Revenue"
      value: "revenue_cross_sell"
    }
    allowed_value: {
      label: "Cross-Sell Organizations"
      value: "organizations_cross_sell"
    }
  }

  dimension: has_product {
    # hidden: yes
    type: yesno
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered %}
          true
        {% else %}
          false
        {% endif %} ;;
  }


  # measure: sqo_new_logo_metric {
  #   group_label: "SQO"
  #   label: "# SQO - New Logo"
  #   type: number
  #   sql: case when ${has_product} then ${salesforce_opportunity_line_items.num_sqo_new_logo}
  #     else ${salesforce_opportunities.num_sqo_new_logo} end ;;
  # }

  # measure: sqo_cross_sell_metric {
  #   group_label: "SQO"
  #   label: "# SQO - Cross-Sell"
  #   type: number
  #   sql: case when ${has_product} then ${salesforce_opportunity_line_items.num_sqo_cross_sell}
  #     else ${salesforce_opportunities.num_sqo_cross_sell} end ;;
  # }

  # measure: mrr_new_logo_metric {
  #   group_label: "MRR"
  #   label: "$ MRR - New Logo"
  #   type: number
  #   sql: case when ${has_product} then ${salesforce_opportunity_line_items.expected_mrr_new_logo}
  #     else ${salesforce_opportunities.expected_mrr_new_logo} end ;;
  #   value_format_name: usd_0
  # }

  # measure: mrr_cross_sell_metric {
  #   group_label: "MRR"
  #   label: "$ MRR - Cross-Sell"
  #   type: number
  #   sql: case when ${has_product} then ${salesforce_opportunity_line_items.expected_mrr_new_logo}
  #     else ${salesforce_opportunities.expected_mrr_new_logo} end ;;
  #   value_format_name: usd_0
  # }

  measure: opportunities_new_logo_sales_qualified_target {
    group_label: "Opportunity Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.opportunities_new_logo_sales_qualified_target end ;;
    value_format_name: decimal_0
  }

  measure: expected_mrr_new_logo_target {
    group_label: "Opportunity Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.expected_mrr_new_logo_target end ;;
    value_format_name: usd_0
  }

  measure: opportunities_cross_sell_sales_qualified_target {
    group_label: "Opportunity Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.opportunities_cross_sell_sales_qualified_target end ;;
      value_format_name: decimal_0
  }

  measure: expected_mrr_cross_sell_target {
    group_label: "Opportunity Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.expected_mrr_cross_sell_target end ;;
    value_format_name: usd_0
  }

  measure: organizations_new_logo_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.organizations_new_logo_target end ;;
    value_format_name: decimal_0
  }

  measure: revenue_new_logo_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.revenue_new_logo_target end ;;
    value_format_name: usd_0
  }

  measure: organizations_cross_sell_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.organizations_cross_sell_target end ;;
    value_format_name: decimal_0
  }

  measure: revenue_cross_sell_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} or ${primary_product_code} = 'general'
      then ${TABLE}.revenue_cross_sell_target end ;;
    value_format_name: usd_0
  }

  measure: target_metric {
    group_label: "Dynamic"
    type: number
    sql:
      case
        when {% parameter target_metric_selection %} = 'sqo_new_logo' then ${opportunities_new_logo_sales_qualified_target}
        when {% parameter target_metric_selection %} = 'mrr_new_logo' then ${expected_mrr_new_logo_target}
        when {% parameter target_metric_selection %} = 'sqo_cross_sell' then ${opportunities_cross_sell_sales_qualified_target}
        when {% parameter target_metric_selection %} = 'mrr_cross_sell' then ${expected_mrr_cross_sell_target}
        when {% parameter target_metric_selection %} = 'revenue_new_logo' then ${revenue_new_logo_target}
        when {% parameter target_metric_selection %} = 'organizations_new_logo' then ${organizations_new_logo_target}
        when {% parameter target_metric_selection %} = 'revenue_cross_sell' then ${revenue_cross_sell_target}
        when {% parameter target_metric_selection %} = 'organizations_cross_sell' then ${organizations_cross_sell_target}
      end ;;
    value_format_name: decimal_0
  }

  # measure: target_metric_current_month_adjusted {
  #   group_label: "Dynamic"
  #   type: sum
  #   sql: ${target_metric} ;;
  # }

  measure: actual_metric {
    group_label: "Dynamic"
    type: number
    sql:
      case
        when {% parameter target_metric_selection %} = 'sqo_new_logo' then ${actuals_horseman_region_segment_daily.opportunities_new_logo_sales_qualified}
        when {% parameter target_metric_selection %} = 'mrr_new_logo' then ${actuals_horseman_region_segment_daily.expected_mrr_new_logo}
        when {% parameter target_metric_selection %} = 'sqo_cross_sell' then ${actuals_horseman_region_segment_daily.opportunities_cross_sell_sales_qualified}
        when {% parameter target_metric_selection %} = 'mrr_cross_sell' then ${actuals_horseman_region_segment_daily.expected_mrr_cross_sell}
        when {% parameter target_metric_selection %} = 'revenue_new_logo' then ${actuals_horseman_region_segment_daily.revenue_new_logo}
        when {% parameter target_metric_selection %} = 'organizations_new_logo' then ${actuals_horseman_region_segment_daily.organizations_new_logo}
        when {% parameter target_metric_selection %} = 'revenue_cross_sell' then ${actuals_horseman_region_segment_daily.revenue_cross_sell}
        when {% parameter target_metric_selection %} = 'organizations_cross_sell' then ${actuals_horseman_region_segment_daily.organizations_cross_sell}
      end ;;
    value_format_name: decimal_0
  }

  # measure: actual_metric_eom_adjusted {
  #   group_label: "Dynamic"
  #   type: number
  #   sql:
  #     case
  #       when {% parameter target_metric_selection %} = 'sqo_new_logo' then ${sqo_new_logo_metric} / ${current_month_multiplier}
  #       when {% parameter target_metric_selection %} = 'mrr_new_logo' then ${mrr_new_logo_metric} / ${current_month_multiplier}
  #       when {% parameter target_metric_selection %} = 'sqo_cross_sell' then ${sqo_cross_sell_metric} / ${current_month_multiplier}
  #       when {% parameter target_metric_selection %} = 'mrr_cross_sell' then ${mrr_cross_sell_metric} / ${current_month_multiplier}
  #     end ;;
  #   value_format_name: decimal_0
  # }

  # measure: expected_target_current_date_adjusted {
  #   group_label: "Dynamic"
  #   type: number
  #   sql:
  #     case
  #       when {% parameter target_metric_selection %} = 'sqo_new_logo' then ${opportunities_new_logo_sales_qualified_target_current_month_adjusted}
  #       when {% parameter target_metric_selection %} = 'mrr_new_logo' then ${expected_mrr_new_logo_target_current_month_adjusted}
  #       when {% parameter target_metric_selection %} = 'sqo_cross_sell' then ${opportunities_cross_sell_sales_qualified_target_current_month_adjusted}
  #       when {% parameter target_metric_selection %} = 'mrr_cross_sell' then ${expected_mrr_cross_sell_target_current_month_adjusted}
  #     end ;;
  #   value_format_name: decimal_0
  # }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of target - that are defined by RevOps team - AMS, EMEA, BRAZIL or APAC"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary Product of target, e.g. EOR"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Subregion of target - that are defined by RevOps team - UKI, BENELUX, DACH, LATAM NON-BRAZIL etc."
  }

  dimension: qualifying_source_category {
    type: string
    sql: ${TABLE}.qualifying_source_category ;;
    description: "Horseman of target - Inbound Marketing Direct, Inbound Marketing Influenced, Inbound Product, Inbound Partner, Inbound Partner Influenced, Outbound SDR, Outbound AE"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "Company size segment the target is for (SMB, ENT, MM)"
  }

  dimension: sub_segment {
    type: string
    sql: ${TABLE}.sub_segment ;;
    description: "Company size segment the target is for (SMB, ENT, MM)"
  }



##################
#----MEASURES----#
##################

#{

  # measure: count {
  #   hidden: yes
  #   type: count
  #   drill_fields: [detail*]
  # }

  # measure: opportunities_new_logo_sales_qualified_target {
  #   group_label: "SQO"
  #   label: "SQO Target - New Logo"
  #   type: sum
  #   sql: case when ${has_product} and ${primary_product_code} != 'general' then ${TABLE}.opportunities_new_logo_sales_qualified_target
  #     when not ${has_product} and ${primary_product_code} = 'general' then ${TABLE}.opportunities_new_logo_sales_qualified_target
  #     end ;;
  #   value_format_name: decimal_0
  #   description: "New Logo Sales Qualified Opportunity(SQO) target value"
  # }

  # measure: opportunities_cross_sell_sales_qualified_target {
  #   group_label: "SQO"
  #   label: "SQO Target - Cross-Sell"
  #   type: sum
  #   sql: case when ${has_product} and ${primary_product_code} != 'general' then ${TABLE}.opportunities_cross_sell_sales_qualified_target
  #     when not ${has_product} and ${primary_product_code} = 'general' then ${TABLE}.opportunities_cross_sell_sales_qualified_target
  #     end ;;
  #   value_format_name: decimal_0
  #   description: "Cross-Sell Sales Qualified Opportunity(SQO) target value"
  # }

  # measure: opportunities_new_logo_sales_qualified_target_current_month_adjusted {
  #   group_label: "SQO"
  #   label: "SQO Target - New Logo (Current Month Adjusted)"
  #   type: number
  #   sql: ${opportunities_new_logo_sales_qualified_target} * ${current_month_multiplier} ;;
  #   description: "Sales Qualified Opportunity(SQO) target value - for current month, it is realized for number of day of month passed"
  #   value_format_name: decimal_0
  # }

  # measure: opportunities_cross_sell_sales_qualified_target_current_month_adjusted {
  #   group_label: "SQO"
  #   label: "SQO Target - Cross-Sell (Current Month Adjusted)"
  #   type: number
  #   sql: ${opportunities_cross_sell_sales_qualified_target} * ${current_month_multiplier} ;;
  #   description: "Sales Qualified Opportunity(SQO) target value - for current month, it is realized for number of day of month passed"
  #   value_format_name: decimal_0
  # }

  measure: days_in_month {
    hidden: yes
    type: min
    sql: ${TABLE}.days_in_month ;;
  }

  # measure: expected_mrr_new_logo_target {
  #   group_label: "MRR"
  #   label: "$ MRR Target - New Logo"
  #   type: sum
  #   sql: case when ${has_product} and ${primary_product_code} != 'general' then ${TABLE}.expected_mrr_new_logo_target
  #   when not ${has_product} and ${primary_product_code} = 'general' then ${TABLE}.expected_mrr_new_logo_target
  #   end ;;
  #   value_format_name: usd_0
  #   description: "$ New Logo MRR target value"
  # }

  # measure: expected_mrr_new_logo_target_current_month_adjusted {
  #   group_label: "MRR"
  #   label: "$ MRR Target - New Logo (Current Month Adjusted)"
  #   type: number
  #   sql: ${expected_mrr_new_logo_target} * ${current_month_multiplier}  ;;
  #   value_format_name: usd_0
  #   description: "$ MRR target value New Logo - for current month, it is realized for number of day of month passed"
  # }

  # measure: expected_mrr_cross_sell_target {
  #   group_label: "MRR"
  #   label: "$ MRR Target - Cross-Sell"
  #   type: sum
  #   sql: case when ${has_product} and ${primary_product_code} != 'general' then ${TABLE}.expected_mrr_cross_sell_target
  #         when not ${has_product} and ${primary_product_code} = 'general' then ${TABLE}.expected_mrr_cross_sell_target
  #         end ;;
  #   value_format_name: usd_0
  #   description: "$ Cross-Sell MRR target value"
  # }

  # measure: expected_mrr_cross_sell_target_current_month_adjusted {
  #   group_label: "MRR"
  #   label: "$ MRR Target - Cross-Sell (Current Month Adjusted)"
  #   type: number
  #   sql: ${expected_mrr_cross_sell_target} * ${current_month_multiplier}  ;;
  #   value_format_name: usd_0
  #   description: "$ Cross-Sell MRR target value - for current month, it is realized for number of day of month passed"
  # }

  # measure: actual_vs_target {
  #   group_label: "Dynamic"
  #   label: "% Actual vs Target"
  #   type: number
  #   sql: ${actual_metric} / nullif(${target_metric_current_month_adjusted}, 0) ;;
  #   value_format_name: percent_0
  #   # drill_fields: [detail*]
  # }

  # measure: num_sqo_new_logo_vs_target {
  #   label: "% SQO vs Target - New Logo"
  #   group_label: "SQO"
  #   type: number
  #   sql: 1.0 * ${sqo_new_logo_metric} / nullif(${opportunities_new_logo_sales_qualified_target}, 0) ;;
  #   value_format_name: percent_1
  #   drill_fields: [detail*]
  # }

  # measure: num_sqo_cross_sell_vs_target {
  #   label: "% SQO vs Target - Cross-Sell"
  #   group_label: "SQO"
  #   type: number
  #   sql: 1.0 * ${sqo_cross_sell_metric} / nullif(${opportunities_cross_sell_sales_qualified_target}, 0) ;;
  #   value_format_name: percent_1
  #   drill_fields: [detail*]
  # }

  # measure: mrr_new_logo_vs_target {
  #   label: "% eMRR vs Target - New Logo"
  #   group_label: "MRR"
  #   type: number
  #   sql: 1.0 * ${mrr_new_logo_metric} / nullif(${expected_mrr_new_logo_target}, 0) ;;
  #   value_format_name: percent_1
  #   drill_fields: [detail*]
  # }

  # measure: mrr_cross_sell_vs_target {
  #   label: "% eMRR vs Target - Cross-Sell"
  #   group_label: "MRR"
  #   type: number
  #   sql: 1.0 * ${mrr_cross_sell_metric} / nullif(${expected_mrr_cross_sell_target}, 0) ;;
  #   value_format_name: percent_1
  #   drill_fields: [detail*]
  # }


}

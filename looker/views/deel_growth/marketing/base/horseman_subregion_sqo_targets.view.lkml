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

   set: detail {
     fields: [actual_metric, target_metric_current_month_adjusted]
   }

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
      day_of_month,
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
      label: "New Logo SQO (2024)"
      value: "sqo_new_logo_2024"
    }
    allowed_value: {
      label: "New Logo eMRR"
      value: "mrr_new_logo"
    }
    allowed_value: {
      label: "New Logo eMRR (2024)"
      value: "mrr_new_logo_2024"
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
    hidden: yes
    type: yesno
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered %}
          true
        {% else %}
          false
        {% endif %} ;;
  }

  dimension: is_selected_product_row {
    type: yesno
    sql: (${has_product} and ${primary_product_code} != 'general') or (not ${has_product} and ${primary_product_code} = 'general') ;;
  }

  measure: opportunities_new_logo_sales_qualified_target {
    group_label: "Opportunity Targets"
    type: sum
    sql:  ${TABLE}.opportunities_new_logo_sales_qualified_target ;;
    value_format_name: decimal_0
  }

  measure: expected_mrr_new_logo_target {
    group_label: "Opportunity Targets"
    type: sum
    sql: case when ${has_product} -- or ${primary_product_code} = 'general'
      then ${TABLE}.expected_mrr_new_logo_target end ;;
    value_format_name: usd_0
  }

  measure: opportunities_cross_sell_sales_qualified_target {
    group_label: "Opportunity Targets"
    type: sum
    sql: case when ${has_product} -- or ${primary_product_code} = 'general'
      then ${TABLE}.opportunities_cross_sell_sales_qualified_target end ;;
      value_format_name: decimal_0
  }

  measure: expected_mrr_cross_sell_target {
    group_label: "Opportunity Targets"
    type: sum
    sql: case when ${has_product} -- or ${primary_product_code} = 'general'
      then ${TABLE}.expected_mrr_cross_sell_target end ;;
    value_format_name: usd_0
  }

  measure: organizations_new_logo_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} -- or ${primary_product_code} = 'general'
      then ${TABLE}.organizations_new_logo_target end ;;
    value_format_name: decimal_0
  }

  measure: revenue_new_logo_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} -- or ${primary_product_code} = 'general'
      then ${TABLE}.revenue_new_logo_target end ;;
    value_format_name: usd_0
  }

  measure: organizations_cross_sell_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} -- or ${primary_product_code} = 'general'
      then ${TABLE}.organizations_cross_sell_target end ;;
    value_format_name: decimal_0
  }

  measure: revenue_cross_sell_target {
    group_label: "Revenue Targets"
    type: sum
    sql: case when ${has_product} -- or ${primary_product_code} = 'general'
      then ${TABLE}.revenue_cross_sell_target end ;;
    value_format_name: usd_0
  }

  measure: target_metric {
    group_label: "Dynamic"
    type: sum
    sql:
      case
        when {% parameter target_metric_selection %} in ('sqo_new_logo', 'sqo_new_logo_2024')  then ${TABLE}.opportunities_new_logo_sales_qualified_target
        when {% parameter target_metric_selection %} in ('mrr_new_logo', 'mrr_new_logo_2024') then ${TABLE}.expected_mrr_new_logo_target
        when {% parameter target_metric_selection %} = 'sqo_cross_sell' then ${TABLE}.opportunities_cross_sell_sales_qualified_target
        when {% parameter target_metric_selection %} = 'mrr_cross_sell' then ${TABLE}.expected_mrr_cross_sell_target
        when {% parameter target_metric_selection %} = 'revenue_new_logo' then ${TABLE}.revenue_new_logo_target
        when {% parameter target_metric_selection %} = 'organizations_new_logo' then ${TABLE}.organizations_new_logo_target
        when {% parameter target_metric_selection %} = 'revenue_cross_sell' then ${TABLE}.revenue_cross_sell_target
        when {% parameter target_metric_selection %} = 'organizations_cross_sell' then ${TABLE}.organizations_cross_sell_target
      end ;;
    value_format_name: decimal_0
  }

  measure: target_metric_current_month_adjusted {
    group_label: "Dynamic"
    type: sum
    sql:
      case
        when {% parameter target_metric_selection %} in ('sqo_new_logo', 'sqo_new_logo_2024')  then ${TABLE}.opportunities_new_logo_sales_qualified_target
        when {% parameter target_metric_selection %} in ('mrr_new_logo', 'mrr_new_logo_2024') then ${TABLE}.expected_mrr_new_logo_target
        when {% parameter target_metric_selection %} = 'sqo_cross_sell' then ${TABLE}.opportunities_cross_sell_sales_qualified_target
        when {% parameter target_metric_selection %} = 'mrr_cross_sell' then ${TABLE}.expected_mrr_cross_sell_target
        when {% parameter target_metric_selection %} = 'revenue_new_logo' then ${TABLE}.revenue_new_logo_target
        when {% parameter target_metric_selection %} = 'organizations_new_logo' then ${TABLE}.organizations_new_logo_target
        when {% parameter target_metric_selection %} = 'revenue_cross_sell' then ${TABLE}.revenue_cross_sell_target
        when {% parameter target_metric_selection %} = 'organizations_cross_sell' then ${TABLE}.organizations_cross_sell_target
      end * ${TABLE}.current_month_multiplier ;;
    value_format_name: decimal_0
  }

  measure: actual_metric {
    group_label: "Dynamic"
    type: number
    sql:
      case
        when {% parameter target_metric_selection %} = 'sqo_new_logo' then ${actuals_horseman_region_segment_daily.opportunities_new_logo_sales_qualified}
        when {% parameter target_metric_selection %} = 'sqo_new_logo_2024' then ${actuals_horseman_region_segment_daily.opportunities_new_logo_sales_qualified_2024}
        when {% parameter target_metric_selection %} = 'mrr_new_logo' then ${actuals_horseman_region_segment_daily.expected_mrr_new_logo}
        when {% parameter target_metric_selection %} = 'mrr_new_logo_2024' then ${actuals_horseman_region_segment_daily.expected_mrr_new_logo_2024}
        when {% parameter target_metric_selection %} = 'sqo_cross_sell' then ${actuals_horseman_region_segment_daily.opportunities_cross_sell_sales_qualified}
        when {% parameter target_metric_selection %} = 'mrr_cross_sell' then ${actuals_horseman_region_segment_daily.expected_mrr_cross_sell}
        when {% parameter target_metric_selection %} = 'revenue_new_logo' then ${actuals_horseman_region_segment_daily.revenue_new_logo}
        when {% parameter target_metric_selection %} = 'organizations_new_logo' then ${actuals_horseman_region_segment_daily.organizations_new_logo}
        when {% parameter target_metric_selection %} = 'revenue_cross_sell' then ${actuals_horseman_region_segment_daily.revenue_cross_sell}
        when {% parameter target_metric_selection %} = 'organizations_cross_sell' then ${actuals_horseman_region_segment_daily.organizations_cross_sell}
      end ;;
    value_format_name: decimal_0
  }

  measure: actual_vs_target {
    type: number
    sql: ${actual_metric} / nullif(${target_metric_current_month_adjusted}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
  }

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

  dimension: qualifying_horseman {
    type: string
    sql: ${TABLE}.qualifying_horseman ;;
    description: "Horseman of target - Marketing, Partner, AE, SDR or CS"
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

  measure: days_in_month {
    type: min
    sql: ${TABLE}.days_in_month ;;
  }

}

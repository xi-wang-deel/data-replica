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
    fields: [sqo_metric, sqo_target_current_month_adjusted, mrr_metric,  mrr_target_current_month_adjusted]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: horseman_subregion_month_id {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.horseman_subregion_month_id ;;
    description: "Primary key"
  }

  dimension_group: target {
    group_label: "Sales Targets"
    type: time
    timeframes: [
      date,
      month,
      month_name,
      quarter,
      year
    ]
    sql: ${TABLE}.target_month ;;
    description: "Calendar month of target"
  }

  parameter: target_metric_selection {
    type: string
    allowed_value: {
      label: "New Business SQO vs SQO Target"
      value: "sqo"
    }
    allowed_value: {
      label: "New Business eMRR"
      value: "mrr"
    }
  }

  dimension: has_product {
    # hidden: yes
    type: yesno
    sql: {% if product._is_selected or product._is_filtered %}
          true
        {% else %}
          false
        {% endif %} ;;
  }


  measure: sqo_metric {
    group_label: "SQO"
    label: "# SQO"
    type: number
    sql: case when ${has_product} then ${salesforce_opportunity_line_items.num_sqo}
      else ${salesforce_opportunities.num_sales_qualified_opportunities} end ;;
  }

  measure: mrr_metric {
    group_label: "MRR"
    label: "$ MRR"
    type: number
    sql: case when ${has_product} then ${salesforce_opportunity_line_items.expected_mrr}
      else ${salesforce_opportunities.expected_mrr} end ;;
    value_format_name: usd_0
  }

  measure: target_metric {
    group_label: "Dynamic"
    type: number
    sql:
      case
        when {% parameter target_metric_selection %} = 'sqo' then ${sqo_target}
        when {% parameter target_metric_selection %} = 'mrr' then ${mrr_target}
      end ;;
    value_format_name: decimal_0
  }

  measure: actual_metric {
    group_label: "Dynamic"
    type: number
    sql:
      case
        when {% parameter target_metric_selection %} = 'sqo' then ${sqo_metric}
        when {% parameter target_metric_selection %} = 'mrr' then ${mrr_metric}
      end ;;
    value_format_name: decimal_0
  }

  measure: actual_metric_eom_adjusted {
    group_label: "Dynamic"
    type: number
    sql:
      case
        when {% parameter target_metric_selection %} = 'sqo' then ${sqo_metric} / ${current_month_multiplier}
        when {% parameter target_metric_selection %} = 'mrr' then ${mrr_metric} / ${current_month_multiplier}
      end ;;
    value_format_name: decimal_0
  }

  measure: expected_target_current_date_adjusted {
    group_label: "Dynamic"
    type: number
    sql:
      case
        when {% parameter target_metric_selection %} = 'sqo' then ${sqo_target_current_month_adjusted}
        when {% parameter target_metric_selection %} = 'mrr' then ${mrr_target_current_month_adjusted}
      end ;;
    value_format_name: decimal_0
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of target - that are defined by RevOps team - AMS, EMEA, BRAZIL or APAC"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "Primary Product of target, e.g. EOR"
  }

  dimension: subregion {
    type: string
    sql: ${TABLE}.subregion ;;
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


##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

  measure: sqo_target {
    group_label: "SQO"
    label: "SQO Target"
    type: sum
    sql: case when ${has_product} and ${product} != 'GENERAL' then ${TABLE}.sqo_target
       when not ${has_product} and ${product} = 'GENERAL' then ${TABLE}.sqo_target
      end ;;
    value_format_name: decimal_0
    description: "Sales Qualified Opportunity(SQO) target value"
  }

  measure: sqo_target_current_month_adjusted {
    group_label: "SQO"
    label: "SQO Target (Current Month Adjusted)"
    type: number
    sql: ${sqo_target} * ${current_month_multiplier} ;;
    description: "Sales Qualified Opportunity(SQO) target value - for current month, it is realized for number of day of month passed"
    value_format_name: decimal_0
  }

  measure: current_month_multiplier {
    hidden: yes
    type: min
    sql: ${TABLE}.current_month_multiplier ;;
  }

  measure: days_in_month {
    hidden: yes
    type: min
    sql: ${TABLE}.days_in_month ;;
  }

  measure: mrr_target {
    group_label: "MRR"
    label: "$ MRR Target"
    type: sum
    sql: case when ${has_product} and ${product} != 'GENERAL' then ${TABLE}.mrr_target
    when not ${has_product} and ${product} = 'GENERAL' then ${TABLE}.mrr_target
    end ;;
    value_format_name: usd_0
    description: "$ MRR target value"
  }

  measure: mrr_target_current_month_adjusted {
    group_label: "MRR"
    label: "$ MRR Target (Current Month Adjusted)"
    type: number
    sql: ${mrr_target} * ${current_month_multiplier}  ;;
    value_format_name: usd_0
    description: "$ MRR target value - for current month, it is realized for number of day of month passed"
  }

  measure: actual_vs_target {
    group_label: "Dynamic"
    label: "% Actual vs Target"
    type: number
    sql: ${actual_metric} / nullif(${expected_target_current_date_adjusted}, 0) ;;
    value_format_name: percent_0
    drill_fields: [detail*]
  }

  measure: num_sqo_vs_target {
    label: "SQO vs Target %"
    group_label: "SQO"
    type: number
    sql: 1.0 * ${sqo_metric} / nullif(${sqo_target}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: num_mrr_vs_target {
    label: "MRR vs Target %"
    group_label: "MRR"
    type: number
    sql: 1.0 * ${mrr_metric} / nullif(${mrr_target}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
  }


}

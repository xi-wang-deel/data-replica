view: horseman_subregion_sqo_targets {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.horseman_subregion_sqo_targets
    -- if prod -- analytics.dbt_marketing.horseman_subregion_sqo_targets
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
    fields: [
    ]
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

  dimension: is_current_month {
    hidden: yes
    type: yesno
    sql: ${target_month} = to_char(date_trunc(month, current_date), 'YYYY-MM') ;;
  }

  dimension: current_month_multiplier {
    hidden: yes
    type: number
    sql: case when ${is_current_month}
        then (extract(day from current_date) - 1)
          / (extract(day from current_date) + datediff(days, current_date, date_trunc(month, dateadd('month', 1, current_date))) - 1)
          else 1 end;;
  }

  dimension: region {
    group_label: "Sales Targets"
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of target - that are defined by RevOps team - AMS, EMEA, BRAZIL or APAC"
  }

  dimension: product {
    group_label: "Sales Targets"
    type: string
    sql: ${TABLE}.product ;;
    description: "Primary Product of target, e.g. EOR"
  }

  dimension: subregion {
    group_label: "Sales Targets"
    type: string
    sql: ${TABLE}.subregion ;;
    description: "Subregion of target - that are defined by RevOps team - UKI, BENELUX, DACH, LATAM NON-BRAZIL etc."
  }

  dimension: horseman {
    group_label: "Sales Targets"
    type: string
    sql: ${TABLE}.horseman ;;
    description: "Horseman of target - Inbound Marketing Direct, Inbound Marketing Influenced, Inbound Product, Inbound Partner, Inbound Partner Influenced, Outbound SDR, Outbound AE"
  }

  dimension: segment {
    group_label: "Sales Targets"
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
    group_label: "Sales Targets"
    label: "SQO Target"
    type: sum
    sql: ${TABLE}.sqo_target ;;
    value_format_name: decimal_0
    description: "Sales Qualified Opportunity(SQO) target value"
  }

  measure: sqo_target_current_month_adjusted{
    group_label: "Sales Targets"
    label: "SQO Target (Current Month Adjusted)"
    type: number
    sql: ${sqo_target} * ${current_month_multiplier} ;;
    description: "Sales Qualified Opportunity(SQO) target value - for current month, it is realized for number of day of month passed"
    value_format_name: decimal_0
  }

  measure: mrr_target {
    group_label: "Sales Targets"
    label: "$ MRR Target"
    type: sum
    sql: ${TABLE}.mrr_target  ;;
    value_format_name: usd_0
    description: "$ MRR target value"
  }

  measure: mrr_target_current_month_adjusted {
    group_label: "Sales Targets"
    label: "$ MRR Target (Current Month Adjusted)"
    type: number
    sql: ${mrr_target} * ${current_month_multiplier}  ;;
    value_format_name: usd_0
    description: "$ MRR target value - for current month, it is realized for number of day of month passed"
  }

  measure: num_sqo_vs_target {
    label: "SQO vs Target %"
    group_label: "Sales Targets"
    type: number
    sql: 1.0 * ${salesforce_opportunities.num_qualified_meeting_opportunities} / nullif(${sqo_target}, 0) ;;
    value_format_name: percent_1
  }

#}

}

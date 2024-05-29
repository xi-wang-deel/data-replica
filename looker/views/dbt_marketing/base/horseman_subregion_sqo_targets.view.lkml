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

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of target - that are defined by RevOps team - AMS, EMEA, BRAZIL or APAC"
  }

  dimension: subregion {
    type: string
    sql: ${TABLE}.subregion ;;
    description: "Subregion of target - that are defined by RevOps team - UKI, BENELUX, DACH, LATAM NON-BRAZIL etc."
  }

  dimension: horseman {
    type: string
    sql: ${TABLE}.horseman ;;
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
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: sqo_target {
    group_label: "Counts"
    label: "SQO Target"
    type: sum
    sql: iff(date_trunc(month, current_date) = cast(${target_date} as datetime), div0(${TABLE}.sqo_target, dayofmonth(last_day(current_date))) *dayofmonth(current_date), ${TABLE}.sqo_target)  ;;
    value_format_name: decimal_0
    description: "Sales Qualified Opportunity(SQO) target value - for current month, it is realized for number of day of month passed"
    sql_distinct_key: ${horseman_subregion_month_id} ;;
  }

  measure: num_sqo_vs_target {
    label: "SQO vs Target %"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${salesforce_opportunities.num_sales_qualified_opportunities} / nullif(${sqo_target}, 0) ;;
    value_format_name: percent_1
  }

#}

}

view: paid_channels_subregion_sqo_targets {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.paid_channels_subregion_sqo_targets
    -- if prod -- analytics.marketing.paid_channels_subregion_sqo_targets
    ;;

##################
#---DIMENSIONS---#
##################

#{

  dimension: channel_month_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: target {
    type: time
    timeframes: [month]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TARGET_MONTH" ;;
  }

  dimension: subregion {
    type: string
    sql: ${TABLE}."SUBREGION" ;;
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}."DEEL_REGION" ;;
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
  }

  measure: sqo_target {
    type: sum
    sql:${TABLE}."SQO_TARGET" ;;
    value_format_name: decimal_0
  }

  measure: non_demo_srl_target {
    type: sum
    sql:${TABLE}."NON_DEMO_SRL_TARGET" ;;
    value_format_name: decimal_0
  }

#}

}

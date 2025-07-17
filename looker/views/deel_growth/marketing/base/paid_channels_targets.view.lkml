view: paid_channels_targets {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.paid_channels_targets
    -- if prod -- analytics.marketing.paid_channels_targets
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'RAMAZAN_BASARAN' ;;
## Created date:11/07/23;;
## Updated date:11/07/23;;
## Description:;;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: unique_key {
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

    dimension: region_tier {
      type: string
      sql: ${TABLE}."REGION_TIER" ;;
    }

    dimension: channel {
      type: string
      sql: ${TABLE}."CHANNEL" ;;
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

  measure: spend_budget {
    type: sum
    sql:${TABLE}."SPEND_BUDGET" ;;
    value_format_name: usd_0
  }

  measure: demo_occurred_target {
    type: sum
    sql:${TABLE}."DEMO_OCCURRED_TARGET" ;;
    value_format_name: decimal_0
  }

  measure: download_target {
    type: sum
    sql:${TABLE}."DOWNLOAD_TARGET" ;;
    value_format_name: decimal_0
  }

  measure: sqo_target {
    type: sum
    sql:${TABLE}."SQO_TARGET" ;;
    value_format_name: decimal_0
  }

  measure: srl_target {
    type: sum
    sql:${TABLE}."SRL_TARGET" ;;
    value_format_name: decimal_0
  }

#}

}

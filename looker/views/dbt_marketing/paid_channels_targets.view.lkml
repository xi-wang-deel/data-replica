view: paid_channels_targets {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.paid_channels_targets
    -- if prod -- analytics.dbt_marketing.paid_channels_targets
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

    dimension: channel_month_id {
      type: string
      primary_key: yes
      hidden: yes
      sql: ${TABLE}."CHANNEL_MONTH_ID" ;;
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

#}

}

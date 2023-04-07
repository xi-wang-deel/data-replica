view: attribution {
  sql_table_name: "DBT_MARKETING"."ATTRIBUTION"
    ;;

  parameter: attribution_model {
    type: string
    allowed_value: {
      value: "First Touch"
    }
    allowed_value: {
      value: "Last Touch"
    }
    allowed_value: {
      value: "Even Touch"
    }
    allowed_value: {
      value: "50-50"
    }
    allowed_value: {
      value: "Position Decay"
    }
  }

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

  measure: num_closed_won {
    group_label: "Opportunity Conversions"
    type: sum
    sql: ${TABLE}."CLOSED_WON" * ${opportunity_attribution_model} ;;
    value_format_name: decimal_1
    }

  measure: num_demo_booked {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."DEMO_BOOKED" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    }

  measure: num_prospects {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${prospect_attribution_model} ;;
    value_format_name: decimal_1
  }


  dimension: heap_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."HEAP_ID" ;;
  }

  measure: num_marketing_qualified {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."MARKETING_QUALIFIED" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    }

  dimension_group: marketing_qualified {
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
    sql: ${TABLE}.CAST(${TABLE}."MARKETING_QUALIFIED_AT" AS TIMESTAMP_NTZ) ;;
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

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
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

  dimension_group: prospect_created {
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

  dimension: prospect_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."PROSPECT_ID" ;;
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

  measure: num_sales_qualified {
    group_label: "Opportunity Conversions"
    type: sum
    sql: ${TABLE}."SALES_QUALIFIED" * ${opportunity_attribution_model} ;;
    value_format_name: decimal_1
    }

  measure: num_sales_working {
    group_label: "Prospect Conversions"
    type: sum
    sql: ${TABLE}."SALES_WORKING" * ${prospect_attribution_model} ;;
    value_format_name: decimal_1
    }

  dimension: surrogate_campaign_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}."SURROGATE_CAMPAIGN_ID" ;;
  }

  dimension: touchpoint_id {
    primary_key: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}."TOUCHPOINT_ID" ;;
  }

  dimension: touchpoint_source {
    type: string
    sql: ${TABLE}."TOUCHPOINT_SOURCE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}

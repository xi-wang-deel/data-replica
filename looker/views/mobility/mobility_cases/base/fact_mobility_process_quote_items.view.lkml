view: fact_mobility_process_quote_items {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_process_quote_items
   -- if prod -- analytics.mobility.fact_mobility_process_quote_items
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/02/24;;
## Updated date:04/02/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [quote_id,
            quote_item_id,
            created_at_date,
            quote_item_type_name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: quote_item_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.quote_item_id ;;
    description: "Unique ID for the record"
  }

  dimension: quote_id {
    type: string
    sql: ${TABLE}.quote_id ;;
    description: "Unique ID for the record"
  }

  dimension: amount {
    type: string
    sql: ${TABLE}.quote_item_amount ;;
    description: "Amount charged for this item"
  }

  dimension: usd_amount {
    type: number
    sql: ${TABLE}.quote_item_usd_amount ;;
    description: "Amount charged for this item in USD"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when record was created"
  }

  dimension: quote_item_type_name {
    type: string
    sql: ${TABLE}.quote_item_type_name ;;
    description: "The quote item type"
  }

  dimension: quote_item_type_description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Quote Item Type description"
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}.quote_item_type_report_type ;;
    description: "Quote Item type report type"
  }

  dimension: government_fee_item {
    type: number
    sql: ${TABLE}.quote_item_total_government_fee_items ;;
    description: "Quote Item flag whether the item is considered a government fee. Values are either 0 for false or 1 for true"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: total_item_amount_usd {
    type: sum
    sql: ${usd_amount} ;;
    drill_fields: [detail*]
    value_format_name: million_thousand_value_format
  }

  measure: quote_items {
    type: list
    list_field: quote_item_type_name
  }

#}

}

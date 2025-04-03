view: lifecycle_marketing_performance_daily {
  fields_hidden_by_default: yes
  sql_table_name:
  -- if dev -- dev_analytics.marketing.lifecycle_marketing_performance_daily
  -- if prod -- analytics.marketing.lifecycle_marketing_performance_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:30/12/24;;
## Updated date:30/12/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
  }

##################
#---MEASURES---#
##################

  measure: opportunities_closed_won {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won"
    sql: ${TABLE}.opportunities_closed_won ;;
    description: "The number of non-new logo opportunities that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: ${TABLE}.opportunities_closed_won_marketing_direct ;;
    description: "The number of non-new logo opportunities qualified through direct marketing, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified {
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}.opportunities_sales_qualified ;;
    description: "The number of non-new logo opportunities that stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}.opportunities_sales_qualified_marketing_direct ;;
    description: "The number of non-new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: prospects_sales_ready {
    type: sum
    group_label: "Conversions"
    label: "# SRL"
    sql: ${TABLE}.prospects_sales_ready ;;
    description: "The number of existing business contacts that have been stamped as sales ready leads"
    value_format_name: decimal_1
  }

  measure: prospects_demo_occured {
    type: sum
    group_label: "Conversions"
    label: "# Demos"
    sql: ${TABLE}.prospects_demo_occurred ;;
    description: "The number of existing business contacts for which a demo has occured."
    value_format_name: decimal_1
  }
}

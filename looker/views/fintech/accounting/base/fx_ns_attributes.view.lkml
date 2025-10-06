view: fx_ns_attributes {
  sql_table_name: 
   -- if dev -- dev_analytics.accounting.fx_ns_attributes
   -- if prod -- analytics.accounting.fx_ns_attributes
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MATTIA_BOLOGNESI' ;;
## Created date:08/27/25;;
## Updated date:08/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique Key"
  }

  dimension: base_currency {
    type: string
    sql: ${TABLE}.base_currency ;;
    description: "Base Currency for FX"
  }

  dimension: source_currency {
    type: string
    sql: ${TABLE}.source_currency ;;
    description: "Source Currency for FX"
  }

  dimension: period {
    type: string
    sql: ${TABLE}.period ;;
    description: "Time period of the average"
  }

  dimension: granularity {
    type: string
    sql: ${TABLE}.granularity ;;
    description: "Granularity of the average"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of Fx use, can be PL or BS"
  }

  dimension: avg_exchange_rate {
    type: number
    sql: round(${TABLE}.avg_exchange_rate,6) ;;
    description: "Average Exchange Rate"
  }

#}

}
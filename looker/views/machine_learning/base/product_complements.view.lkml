view: product_complements {
  sql_table_name:
  -- if dev -- dev_analytics.data_science.product_complements
  -- if prod -- analytics.data_science.product_complements
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Maciej Szturo / Nadine Amersi';;
## Created date: 2025-02-18;;
## Updated date:;;
## Description:'Monthly computation of pairwise product co-adoption using the Apriori algorithm'.;;

#}


##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: popularity_percent {
    type: number
    value_format_name: percent_1
    sql: ${TABLE}."POPULARITY_PERCENT" / 100 ;;
    description: "Likelihood of both products appearing together"
  }

  dimension: product_1 {
    type: string
    sql: ${TABLE}."PRODUCT_1" ;;
    description: "First recommendable product as determined in analytics.core.dim_product_features"
  }

  dimension: product_2 {
    type: string
    sql: ${TABLE}."PRODUCT_2" ;;
    description: "Second recommendable product as determined in analytics.core.dim_product_features"
  }

  dimension_group: saved {
    type: time
    timeframes: [date]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SAVED_AT" ;;
    description: "Date computations generated"
  }

  #}

##################
#---MEASURES  ---#
##################

}

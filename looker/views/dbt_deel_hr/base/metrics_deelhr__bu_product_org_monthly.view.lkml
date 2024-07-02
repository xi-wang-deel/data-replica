view: metrics_deelhr__bu_product_org_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_core.metrics_deelhr__bu_product_org_monthly
   -- if prod -- analytics.dbt_core.metrics_deelhr__bu_product_org_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/25/24;;
## Updated date:06/25/24;;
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

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Serves as the primary key for the table, uniquely identifying each record."
  }

  dimension: reporting_month {
    type: date
    sql: ${TABLE}.reporting_month ;;
    description: ""
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: ""
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: ""
  }

  dimension: monthly_sum_features_used {
    type: number
    sql: ${TABLE}.monthly_sum_features_used ;;
    description: "sum of all features used in a given month"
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

#}

}

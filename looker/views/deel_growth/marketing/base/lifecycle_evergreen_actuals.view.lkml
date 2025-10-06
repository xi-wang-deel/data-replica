view: lifecycle_evergreen_actuals {

  derived_table: {
    sql:
        SELECT
          CAST(sales_qualified_date AS DATE) AS reporting_day,
          utm_campaign AS campaign_id,
          SUM(sales_qualified * opportunity_multiplier * product_opportunity_multiplier) AS opportunities_sales_qualified
        FROM
          -- if dev -- dev_analytics.marketing.new_business_attribution
          -- if prod -- analytics.marketing.new_business_attribution
        WHERE opportunity_type_gtm  IN ('cross_sell', 'expansion')
        GROUP BY 1,2
        ;;
  }

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GAVIN_FRIEL' ;;
## Created date:09/02/25;;
## Updated date:09/02/25;;
## Description:Aggregated daily + utm_campaign to avoid duplicate joins ;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: reporting_date {
    label: "Date"
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.reporting_day ;;
    description: ""
  }

  dimension: campaign_id {
    type: string
    sql: ${TABLE}.campaign_id ;;
    description: ""
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: opportunities_sales_qualified {
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}.opportunities_sales_qualified ;;
    description: ""
    value_format_name: decimal_1
  }

#}

}

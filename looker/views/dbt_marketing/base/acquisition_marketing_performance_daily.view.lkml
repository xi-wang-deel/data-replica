view: acquisition_marketing_performance_daily {
  fields_hidden_by_default: yes
  sql_table_name:
  -- if dev -- dev_analytics.marketing.acquisition_marketing_performance_daily
  -- if prod -- analytics.marketing.acquisition_marketing_performance_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:04/11/24;;
## Updated date:04/11/24;;
## Description:'Model that integrates cost, click, and impression data from paid platform APIs with conversions attributed to acquisition marketing efforts.';;

#}

##################
#---DIMENSIONS---#
##################

  dimension_group: reporting {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REPORT_DATE" ;;
  }

  dimension: date_campaign_country_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."DATE_CAMPAIGN_COUNTRY_ID" ;;
  }

  dimension: marketing_program {
    type: string
    sql: ${TABLE}."MARKETING_PROGRAM" ;;
  }

  dimension: marketing_team {
    type: string
    sql: ${TABLE}."MARKETING_TEAM" ;;
  }

  dimension: utm_campaign {
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: iso_country_code_2 {
    type: string
    label: "Country Code"
    sql: ${TABLE}."ISO_COUNTRY_CODE_2" ;;
    description: "ISO country code 2 from traffic in platforms and account in Salesforce."
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
    description: "Segment based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
    description: "Sub-region based on Opportunity Owner, Account Owner, or Campaign, depending on the relevant metric."
  }

##################
#---MEASURES---#
##################

  measure: num_closed_won {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won"
    sql: ${TABLE}."NUM_CLOSED_WON" ;;
    description: "The number of new logo opportunities that have closed as won."
  }

  measure: num_marketing_direct_closed_won {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: ${TABLE}."NUM_MARKETING_DIRECT_CLOSED_WON" ;;
    description: "The number of new logo opportunities qualified through direct marketing, that have closed as won."
  }

  measure: num_marketing_influenced_closed_won {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Influenced"
    sql: ${TABLE}."NUM_MARKETING_INFLUENCED_CLOSED_WON" ;;
    description: "The number of new logo opportunities qualified through marketing influence, that have closed as won."
  }

  measure: num_sales_qualified {
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}."NUM_SALES_QUALIFIED" ;;
    description: "The number of new logo opportunities stamped with sales qualified date."
  }

  measure: num_marketing_direct_sqo {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}."NUM_MARKETING_DIRECT_SQO" ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
  }

  measure: num_marketing_influenced_sqo {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: ${TABLE}."NUM_MARKETING_INFLUENCED_SQO" ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
  }

}

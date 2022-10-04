view: multi_channel_overview_country_dashboard {
  sql_table_name: "DBT_MARKETING"."MULTI_CHANNEL_OVERVIEW_COUNTRY_DASHBOARD"
    ;;

  dimension_group: period {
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
    sql: CAST(${TABLE}."PERIOD" AS TIMESTAMP_NTZ) ;;
  }

  dimension: country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  dimension: channel {
    type: string
    sql: ${TABLE}."CHANNEL" ;;
  }

  dimension: channel_bod {
    type: string
    sql: case
          when ${channel} = 'google_paid_ads' then 'Google'
          when ${channel} = 'facebook_paid_ads' then 'Facebook'
          when ${channel} = 'linkedin_paid_ads' then 'LinkedIn'
          when ${channel} = 'partnerships' then 'Partnerships'
          when (${channel} = 'organic_core' or ${channel} = 'organic_content')  then 'SEO'
          when (${channel} = 'organic_social' or ${channel} = 'organic_twitter')  then 'Social'
          else 'Longtail'
        end
          ;;
  }

  dimension: channel_bod_seo {
    type: string
    sql: case
          when (${channel} = 'organic_core' or ${channel} = 'organic_content')  then 'SEO'
          else 'The Rest'
        end
          ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: uniques {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."UNIQUES" ;;
    drill_fields: []
  }

  measure: uniques_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."UNIQUES" ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_booked {
    type: sum
    value_format: "#########"
    sql:${TABLE}."DEMO_BOOKED" ;;
    drill_fields: []
  }

  measure: demo_booked_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."DEMO_BOOKED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_completed {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."DEMO_COMPLETED" ;;
    drill_fields: []
  }

  measure: demo_completed_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."DEMO_COMPLETED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_converted {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."DEMO_CONVERTED" ;;
    drill_fields: []
  }

  measure: demo_converted_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."DEMO_CONVERTED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: demo_closed {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."DEMO_CLOSED" ;;
    drill_fields: []
  }

  measure: demo_closed_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."DEMO_CLOSED" ELSE NULL END ;;
    drill_fields: []
  }

  measure: ad_spend {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."AD_SPEND" ;;
    drill_fields: []
  }

  measure: ad_spend_MTD {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${TABLE}."AD_SPEND" ;;
    drill_fields: []
  }

  measure: cost_per_demo_booked {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_booked},0) ;;
  }

  measure: cost_per_demo_converted {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_converted},0) ;;
  }

  measure: cost_per_demo_closed {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_closed},0) ;;
  }

  measure: ratio_demo_booked_to_converted {
    type:  number
    value_format_name: percent_2
    sql: ${demo_converted}/NULLIF(${demo_booked},0) ;;
  }

  measure: ratio_demo_converted_to_closed {
    type:  number
    value_format_name: percent_2
    sql: ${demo_closed}/NULLIF(${demo_converted},0) ;;
  }

  measure: ratio_demo_booked_to_closed {
    type:  number
    value_format_name: percent_2
    sql: ${demo_closed}/NULLIF(${demo_booked},0) ;;
  }

  measure: ratio_unique_to_demo_booked {
    type:  number
    value_format_name: percent_2
    sql: ${demo_booked}/NULLIF(${uniques},0) ;;
  }

}
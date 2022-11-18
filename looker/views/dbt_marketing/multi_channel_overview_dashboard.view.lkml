view: multi_channel_overview_dashboard {
  sql_table_name: "DBT_MARKETING"."MULTI_CHANNEL_OVERVIEW_DASHBOARD"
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

  dimension: channel_group {
    type: string
    sql: ${TABLE}."CHANNEL_GROUP" ;;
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

  measure: converted_to_opp {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."CONVERTED_TO_OPP" ;;
    drill_fields: []
  }

  measure: converted_to_opp_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."CONVERTED_TO_OPP" ELSE NULL END ;;
    drill_fields: []
  }

  measure: opp_closed_won {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."OPP_CLOSED_WON" ;;
    drill_fields: []
  }

  measure: opp_closed_won_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."OPP_CLOSED_WON" ELSE NULL END ;;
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

  measure: cost_per_converted_to_opp {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${converted_to_opp},0) ;;
  }

  measure: cost_per_opp_closed_won {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${opp_closed_won},0) ;;
  }

  measure: ratio_demo_booked_to_converted_to_opp {
    type:  number
    value_format_name: percent_2
    sql: ${converted_to_opp}/NULLIF(${demo_booked},0) ;;
  }

  measure: ratio_converted_to_opp_to_opp_closed_won {
    type:  number
    value_format_name: percent_2
    sql: ${opp_closed_won}/NULLIF(${converted_to_opp},0) ;;
  }

  measure: ratio_demo_booked_to_opp_closed_won {
    type:  number
    value_format_name: percent_2
    sql: ${opp_closed_won}/NULLIF(${demo_booked},0) ;;
  }

  measure: ratio_unique_to_demo_booked {
    type:  number
    value_format_name: percent_2
    sql: ${demo_booked}/NULLIF(${uniques},0) ;;
  }

}

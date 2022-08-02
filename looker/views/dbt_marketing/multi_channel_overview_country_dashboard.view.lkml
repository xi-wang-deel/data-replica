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

  dimension: h_attribution_uniques {
    type: number
    hidden:  yes
    sql: ${TABLE}."ATTRIBUTION_UNIQUES" ;;
  }

  dimension: h_attribution_demo_booked {
    type: number
    hidden:  yes
    sql: ${TABLE}."ATTRIBUTION_DEMO_BOOKED" ;;
  }

  dimension: h_attribution_demo_completed {
    type: number
    hidden:  yes
    sql: ${TABLE}."ATTRIBUTION_DEMO_COMPLETED" ;;
  }

  dimension: h_attribution_sqo {
    type: number
    hidden:  yes
    sql: ${TABLE}."ATTRIBUTION_SQO" ;;
  }

  dimension: h_attribution_closed_won {
    type: number
    hidden:  yes
    sql: ${TABLE}."ATTRIBUTION_CLOSED_WON" ;;
  }

  dimension: h_ad_spend {
    type: number
    hidden:  yes
    sql: ${TABLE}."AD_SPEND" ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: uniques {
    type: sum
    value_format: "#########"
    sql: ${h_attribution_uniques} ;;
    drill_fields: []
  }

  measure: uniques_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${h_attribution_uniques} ELSE NULL END ;;
    drill_fields: []
  }

  measure: leads {
    type: sum
    value_format: "#########"
    sql:${h_attribution_demo_booked} ;;
    drill_fields: []
  }

  measure: leads_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${h_attribution_demo_booked} ELSE NULL END ;;
    drill_fields: []
  }

  measure: demos_completed {
    type: sum
    value_format: "#########"
    sql: ${h_attribution_demo_completed} ;;
    drill_fields: []
  }

  measure: demos_completed_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${h_attribution_demo_completed} ELSE NULL END ;;
    drill_fields: []
  }

  measure: SQOs {
    type: sum
    value_format: "#########"
    sql: ${h_attribution_sqo} ;;
    drill_fields: []
  }

  measure: SQOs_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${h_attribution_sqo} ELSE NULL END ;;
    drill_fields: []
  }

  measure: closed_won {
    type: sum
    value_format: "#########"
    sql: ${h_attribution_closed_won} ;;
    drill_fields: []
  }

  measure: closed_won_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${h_attribution_closed_won} ELSE NULL END ;;
    drill_fields: []
  }

  measure: ad_spend {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${h_ad_spend} ;;
    drill_fields: []
  }

  measure: ad_spend_MTD {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${h_ad_spend} ;;
    drill_fields: []
  }

  measure: CPL {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${leads},0) ;;
  }

  measure: CPSQO {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${SQOs},0) ;;
  }

  measure: CAC {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${closed_won},0) ;;
  }

  measure: Ratio_Leads_to_SQO {
    type:  number
    value_format_name: percent_2
    sql: ${SQOs}/NULLIF(${leads},0) ;;
  }

  measure: Ratio_SQO_to_closed_won {
    type:  number
    value_format_name: percent_2
    sql: ${closed_won}/NULLIF(${SQOs},0) ;;
  }

  measure: Ratio_Leads_to_closed_won {
    type:  number
    value_format_name: percent_2
    sql: ${closed_won}/NULLIF(${leads},0) ;;
  }

  measure: Ratio_Uniques_to_Leads {
    type:  number
    value_format_name: percent_2
    sql: ${leads}/NULLIF(${uniques},0) ;;
  }

}
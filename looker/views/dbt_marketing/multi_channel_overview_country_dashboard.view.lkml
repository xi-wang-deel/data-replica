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

  measure: booked_base_region {
    type: number
    value_format: "#########"
    sql: sum(${TABLE}."BOOKED_BASE_REGION")/count(${TABLE}."BOOKED_BASE_REGION") ;;
    drill_fields: []
  }

  measure: converted_base_region {
    type: number
    value_format: "#########"
    sql: sum(${TABLE}."CONVERTED_BASE_REGION")/count(${TABLE}."CONVERTED_BASE_REGION") ;;
    drill_fields: []
  }

  measure: closed_won_base_region {
    type: number
    value_format: "#########"
    sql: sum(${TABLE}."CLOSED_WON_BASE_REGION")/count(${TABLE}."CLOSED_WON_BASE_REGION") ;;
    drill_fields: []
  }

  measure: total_rev {
    type: number
    value_format_name: usd
    sql: sum(${TABLE}."TOTAL_REV")/count(${TABLE}."TOTAL_REV") ;;
    drill_fields: []
  }

  measure: total_paid_org {
    type: number
    value_format: "#########"
    sql: sum(${TABLE}."TOTAL_PAID_ORG")/count(${TABLE}."TOTAL_PAID_ORG") ;;
    drill_fields: []
  }

  measure: revenue_per_org {
    type: number
    value_format_name: usd
    sql: sum(${TABLE}."REVENUE_PER_ORG")/count(${TABLE}."REVENUE_PER_ORG") ;;
    drill_fields: []
  }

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

  measure: demo_form_submitted {
    type: sum
    value_format: "#########"
    sql:${TABLE}."DEMO_FORM_SUBMITTED" ;;
    drill_fields: []
  }

  measure: demo_form_submitted_MTD {
    type: sum
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."DEMO_FORM_SUBMITTED" ELSE NULL END ;;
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

  measure: expected_demo_closed_region {
    type: number
    value_format: "#########"
    sql: ${demo_converted} * NULLIF(${ratio_demo_converted_to_closed_expected_region},0) ;;
    drill_fields: []
  }

  measure: expected_demo_closed_region_MTD {
    type: number
    value_format: "#########"
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${demo_converted} * NULLIF(${ratio_demo_converted_to_closed_expected_region},0) ELSE NULL END ;;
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

  measure: revenue {
    type: sum
    value_format_name: usd
    sql: ${TABLE}."REVENUE" ;;
    drill_fields: []
  }

  measure: revenue_MTD {
    type: sum
    value_format_name: usd
    sql:
    CASE WHEN
    date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${period_raw})
    THEN ${TABLE}."REVENUE" ELSE NULL END ;;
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

  measure: impressions {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."IMPRESSIONS" ;;
    drill_fields: []
  }

  measure: clicks {
    type: sum
    value_format: "#########"
    sql: ${TABLE}."CLICKS" ;;
    drill_fields: []
  }

  measure: CTR {
      type:  number
      value_format_name: percent_2
      sql: ${clicks}/NULLIF(${impressions},0) ;;
      drill_fields: []
    }

  #---COSTS---#

  measure: cost_per_unique {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${uniques},0) ;;
  }

  measure: cost_per_demo_form_submitted {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_form_submitted},0) ;;
  }

  measure: cost_per_demo_booked {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_booked},0) ;;
  }

  measure: cost_per_demo_completed {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_completed},0) ;;
  }

  measure: cost_per_demo_converted {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_converted},0) ;;
  }

  measure: cost_per_expected_demo_closed_region {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${expected_demo_closed_region},0) ;;
  }

  measure: cost_per_demo_closed {
    type:  number
    value_format_name: usd
    sql: ${ad_spend}/NULLIF(${demo_closed},0) ;;
  }

  measure: CPC {
      type:  number
      value_format_name: usd
      sql: ${ad_spend}/NULLIF(${clicks},0) ;;
      drill_fields: []
    }

    measure: CPM {
      type:  number
      value_format_name: usd
      sql: ${ad_spend}/NULLIF((${impressions}/1000),0) ;;
      drill_fields: []
    }

  #---RATIOS---#

  measure: ratio_demo_booked_to_closed_expected_region {
    type:  number
    value_format_name: percent_2
    sql: ${closed_won_base_region}/NULLIF(${booked_base_region},0) ;;
  }

  measure: ratio_demo_converted_to_closed_expected_region {
    type:  number
    value_format_name: percent_2
    sql: ${closed_won_base_region}/NULLIF(${converted_base_region},0) ;;
  }

  measure: ratio_unique_to_demo_form_submitted {
    type:  number
    value_format_name: percent_2
    sql: ${demo_form_submitted}/NULLIF(${uniques},0) ;;
  }

  measure: ratio_demo_form_submitted_to_booked {
    type:  number
    value_format_name: percent_2
    sql: ${demo_booked}/NULLIF(${demo_form_submitted},0) ;;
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
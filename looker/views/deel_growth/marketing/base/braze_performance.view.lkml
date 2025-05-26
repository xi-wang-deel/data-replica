view: braze_performance {
  sql_table_name:
   -- if dev -- dev_analytics.marketing.braze_performance
   -- if prod -- analytics.marketing.braze_performance
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: 'GAVIN_FRIEL' ;;
## Created date: 07/29/24 ;;
## Updated date: 07/29/24 ;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: traffic {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.traffic_date ;;
    description: "The date of the event."
  }

  dimension: campaign_id {
    type: string
    sql: ${TABLE}.campaign_id ;;
    description: "The ID of the campaign."
  }

  dimension: campaign_channel {
    type: string
    sql: ${TABLE}.campaign_channel ;;
    description: "The channel type of the campaign as either email or banner"
  }

  dimension: canvas_step_id {
    type: string
    sql: ${TABLE}.canvas_step_id ;;
    description: "API ID of the canvas step an event belongs to. A canvas step can be thought of as a sub-action of a campaign"
  }

  dimension_group: campaign_start {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.minimum_campaign_traffic_date ;;
    description: "The first send date associated with campaign."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: email_sends {
    label: "# Email Sends"
    type: sum
    sql: ${TABLE}.email_sends ;;
    description: "The number of emails sent."
  }

  measure: email_delivered {
    label: "# Email Delivered"
    type: sum
    sql: ${TABLE}.email_delivered ;;
    description: "The number of emails delivered."
  }

  measure: email_opens {
    label: "# Email Opens"
    type: sum
    sql: ${TABLE}.email_opens ;;
    description: "The number of emails opened."
  }

  measure: email_unique_opens {
    label: "# Unique Email Opens"
    type: sum
    sql: ${TABLE}.unique_email_opens_in_campaign_all_time ;;
    description: "The number of unique email opens over the lifetime of the campaign. Aligns with Braze UI. Should not be viewed using a time dimension."
  }

  measure: email_clicks {
    label: "# Email Clicks"
    type: sum
    sql: ${TABLE}.email_clicks ;;
    description: "The number of email clicks."
  }

  measure: email_unique_clicks {
    label: "# Unique Email Clicks"
    type: sum
    sql: ${TABLE}.unique_email_clicks_in_campaign_all_time ;;
    description: "The number of unique email clicks over the lifetime of the campaign. Aligns with Braze UI. Should not be viewed using a time dimension."
  }

  measure: email_unsubscribes {
    label: "# Email Unsubscribes"
    type: sum
    sql: ${TABLE}.email_unsubscribes ;;
    description: "The number of email unsubscribes."
  }

  measure: banner_sends {
    label: "# Banner Sends"
    type: sum
    sql: ${TABLE}.banner_sends ;;
    description: "The number of banners sent."
  }

  measure: banner_unique_sends {
    label: "# Unique Banner Sends"
    type: sum
    sql: ${TABLE}.unique_banner_sends_in_campaign_all_time ;;
    description: "The number of unique banner sends over the lifetime of the campaign. Should not be viewed using a time dimension."
  }

  measure: banner_impressions {
    label: "# Banner Impressions"
    type: sum
    sql: ${TABLE}.banner_impressions ;;
    description: "The number of banner impressions."
  }

  measure: banner_unique_impressions {
    label: "# Unique Banner Impressions"
    type: sum
    sql: ${TABLE}.unique_banner_impressions_in_campaign_all_time ;;
    description: "The number of unique banner impressions over the lifetime of the campaign. Should not be viewed using a time dimension."
  }

  measure: banner_clicks {
    label: "# Banner Clicks"
    type: sum
    sql: ${TABLE}.banner_total_clicks ;;
    description: "The number of banner clicks."
  }

  measure: banner_unique_clicks {
    label: "# Unique Banner Clicks"
    type: sum
    sql: ${TABLE}.unique_banner_clicks_in_campaign_all_time ;;
    description: "The number of unique banner clicks over the lifetime of the campaign. Should not be viewed using a time dimension."
  }

  measure: banner_dismissals {
    label: "# Banner Dismissals"
    type: sum
    sql: ${TABLE}.banner_dismissals ;;
    description: "The number of banner dismissals."
  }

  measure: num_sales_qualified {
    label: "# SQOs"
    type: sum
    sql: ${TABLE}.num_sales_qualified ;;
    description: "Count of SQOs attributed to Braze by our EBiz attribution model"
    value_format_name: decimal_1
  }

  measure: num_demo_requests {
    label: "# Demo Requests"
    type: sum
    sql: ${TABLE}.num_demo_requests ;;
    description: "Count of demo requests generated coming from traffic source Braze"
  }

  measure: email_open_rate_pct {
    label: "% Email Open Rate"
    type: number
    value_format_name: percent_2
    sql: ${email_opens}/NULLIF(${email_sends}, 0) ;;
    description: "The percentage of sent emails that were opened."
  }

  measure: email_unique_open_rate_pct {
    label: "% Email Unique Open Rate"
    type: number
    value_format_name: percent_2
    sql: ${email_unique_opens}/NULLIF(${email_sends}, 0) ;;
    description: "The percentage of users who opened an email that was sent to them. Aligns with Braze UI. Should not be viewed using a time dimension."
  }

  measure: email_click_rate_pct {
    label: "% Email Click Rate"
    type: number
    value_format_name: percent_2
    sql: ${email_clicks}/NULLIF(${email_sends}, 0) ;;
    description: "The percentage of sent emails that were clicked."
  }

  measure: email_unique_click_rate_pct {
    label: "% Email Unique Click Rate"
    type: number
    value_format_name: percent_2
    sql: ${email_unique_clicks}/NULLIF(${email_sends}, 0) ;;
    description: "The percentage of users who clicked an email that was sent to them. Aligns with Braze UI. Should not be viewed using a time dimension."
  }

  measure: email_unsubscribe_rate_pct {
    label: "% Email Unsubscribe Rate"
    type: number
    value_format_name: percent_2
    sql: ${email_unsubscribes}/NULLIF(${email_sends}, 0) ;;
    description: "The percentage of sent emails that resulted in an unsubscribe."
  }

  measure: banner_unique_click_rate_pct {
    label: "% Banner Unique Click Rate"
    type: number
    value_format_name: percent_2
    sql: ${banner_unique_clicks}/NULLIF(${banner_unique_impressions}, 0) ;;
    description: "The percentage of users who clicked on banners that they saw. Should not be viewed using a time dimension."
  }

  measure: banner_dismissal_rate_pct {
    label: "% Banner Dismissal Rate"
    type: number
    value_format_name: percent_2
    sql: ${banner_dismissals}/NULLIF(${banner_impressions}, 0) ;;
    description: "The percentage of impressions that led to a banner being dismissed."
  }

#}

}

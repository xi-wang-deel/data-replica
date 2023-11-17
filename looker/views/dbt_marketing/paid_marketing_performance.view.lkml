view: paid_marketing_performance {
  sql_table_name: "DBT_MARKETING"."PAID_MARKETING_PERFORMANCE"
    ;;

  dimension_group: traffic {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TRAFFIC_DATE" ;;
  }

  dimension: utm_medium {
    group_label: "UTM Parameters"
    type: string
    sql: LOWER(${TABLE}."UTM_MEDIUM") ;;
  }

  dimension: utm_source {
    group_label: "UTM Parameters"
    type: string
    sql: LOWER(${TABLE}."UTM_SOURCE") ;;
  }

  dimension: utm_medium_source {
    group_label: "UTM Parameters"
    type: string
    sql: CONCAT(${utm_medium}, ' / ', ${utm_source}) ;;
  }

  dimension: utm_campaign {
    group_label: "UTM Parameters"
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: utm_content {
    group_label: "UTM Parameters"
    type: string
    sql: LOWER(${TABLE}."UTM_CONTENT") ;;
  }

  dimension: utm_okr_reporting_grouping {
    group_label: "UTM Parameters"
    description: "This grouping is created for Paid Marketing Team's OKR reporting. Gsheet link: https://docs.google.com/spreadsheets/d/1mJAueSimaQZaVQ9-ZiA3lmOfXHOvKuty8vGwVhkd_Fs/edit#gid=2003389523"
    type: string
    sql: case --acq
            when ${utm_source} in ('google', 'youtube') and ${marketing_campaigns.campaign_group} in ('acq', 'Acq') then 'Acq - Google/YT'
            when ${utm_source} = 'bing' and ${marketing_campaigns.campaign_group} in ('acq', 'Acq') then 'Acq - Bing'
            when ${utm_source} = 'facebook' and ${marketing_campaigns.campaign_group} in ('acq', 'Acq') then 'Acq - Meta'
            when ${utm_source} = 'linkedin' and ${marketing_campaigns.campaign_group} in ('acq', 'Acq') then 'Acq - LinkedIn'
            when ${utm_medium} in ('paid-listicle', 'paid-lead-buy', 'paid-company-listing') and ${marketing_campaigns.campaign_group} in ('acq', 'Acq') then 'Acq - ReviewSites/PaidListicle/LeadBuy'
            when ${marketing_campaigns.campaign_group} in ('acq', 'Acq') then 'Acq - TestChannels'
            --aware
            when ${utm_source} = 'facebook' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Meta'
            when ${utm_source} = 'linkedin' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - LinkedIn'
            when ${utm_source} = 'tiktok' and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Tiktok'
            when ${utm_source} in ('google', 'youtube') and ${marketing_campaigns.campaign_group} = 'aware' then 'Aware - Google/YT'
            --consider
            when ${utm_source} = 'facebook' and ${marketing_campaigns.campaign_group} in ('engage', 'Engage', 'consider') then 'Consider - Meta'
            when ${utm_source} = 'linkedin' and ${marketing_campaigns.campaign_group} in ('engage', 'Engage', 'consider') then 'Consider - LinkedIn'
            when ${utm_source} in ('google', 'youtube') and ${marketing_campaigns.campaign_group} in ('engage', 'Engage', 'consider') then 'Consider - Google/YT'
            when ${utm_medium} = 'sponsored-newsletter' and ${marketing_campaigns.campaign_group} in ('engage', 'Engage', 'consider') then 'Consider - Newsletter'
            when ${utm_medium} = 'paid-content-syndication' and ${marketing_campaigns.campaign_group} in ('engage', 'Engage', 'consider') then 'Consider - ContentSync'
            when ${utm_medium} = 'sponsored-post' and ${marketing_campaigns.campaign_group} in ('engage', 'Engage', 'consider') then 'Consider - SponsoredPost'
            when ${marketing_campaigns.campaign_group} in ('engage', 'Engage', 'consider') then 'Consider - TestChannels'
        end ;;
  }

#{
  dimension: stage_of_ad {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${utm_content}, '_', 1) ;;
  }

  dimension: content_category {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${utm_content}, '_', 2) ;;
  }

  dimension: content_type {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${utm_content}, '_', 3) ;;
  }

  dimension: content_details {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${utm_content}, '_', 4) ;;
  }

  dimension: language {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${utm_content}, '_', 5) ;;
  }

  dimension: creative_name {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${content_details}, '-', 1) ;;
  }

  dimension: other_details {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${content_details}, '-', 2) ;;
  }

  dimension: other_details_2 {
    view_label: "Marketing Contents"
    type: string
    sql: SPLIT_PART(${content_details}, '-', 3) ;;
  }
#}

  dimension: iso_country_code_2 {
    type: string
    sql: ${TABLE}."ISO_COUNTRY_CODE_2" ;;
  }

  dimension: combo_region_tier {
    label: "Region Tier Combo"
    description: "This combo dimension uses prospect region tier for cost by country breakdown provided paid channels and it uses campaign region tier for others."
    type: string
    sql: case
          when ${dim_country.region_tier} is not null then ${dim_country.region_tier}
          when ${marketing_campaigns.campaign_region} = 'ww' then upper(${marketing_campaigns.campaign_region})
          else upper(concat(${marketing_campaigns.campaign_region}, '-', ${marketing_campaigns.campaign_tier}))
        end ;;
  }

  dimension: mtd_flag  {
    type: yesno
    hidden: yes
    sql: date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${TABLE}."TRAFFIC_DATE" )  ;;
  }

  dimension: acq_camp_flag  {
    type: yesno
    hidden: yes
    sql: iff(${marketing_campaigns.campaign_group} in ('acq', 'consider'), true, false)  ;;
  }

  #####################################
  #--PARAMETERS & DYNAMIC DIMENSIONS--#
  #####################################

  parameter: metric_aggregation_level {
    group_label: "Parameter"
    description: "Selection of aggregation level between full month and month to date"
    type: unquoted
    allowed_value: {label: "Full Month" value: "TotalMonth"}
    allowed_value: {label: "Month to Date" value: "MTD"}
  }

  parameter: period_component {
    group_label: "Parameter"
    description: "Selection of granularity of date from day to quarter"
    type: string
    allowed_value: {label: "Day" value: "Day"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }

  parameter: utm_component {
    group_label: "Parameter"
    description: "Selection of granularity of utm parameters"
    type: string
    allowed_value: {label: "Medium" value: "medium"}
    allowed_value: {label: "Medium & Source" value: "medium-source"}
    allowed_value: {label: "Source" value: "source"}
  }

  dimension: d_traffic_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic traffic date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Day' then to_char(${traffic_date})
        when {% parameter period_component %} = 'Week' then to_char(${traffic_week})
        when {% parameter period_component %} = 'Month' then to_char(${traffic_month})
        when {% parameter period_component %} = 'Quarter' then to_char(${traffic_quarter})
      end ;;
  }

  dimension: d_utm_medium_source {
    group_label: "Dynamic Dimension"
    description: "Dynamic UTM grouping. It will be updated with UTM Component parameter."
    sql:
      case
        when {% parameter utm_component %} = 'medium' then ${utm_medium}
        when {% parameter utm_component %} = 'medium-source' then ${utm_medium_source}
        when {% parameter utm_component %} = 'source' then ${utm_source}
      end ;;
  }

  ##############
  #--MEASURES--#
  ##############

  measure: count {
    type: count
  }

  measure: clicks {
    label: "# Clicks"
    description: "Sum of Clicks"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_CLICKS" ;;
  }

  measure: clicks_mtd {
    label: "# Clicks MtD"
    description: "Sum of Clicks - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_CLICKS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: impressions {
    label: "# Impressions"
    description: "Sum of Impressions"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
  }

  measure: impressions_mtd {
    label: "# Impressions MtD"
    description: "Sum of Impressions - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: amound_spend_usd {
    label: "$ Cost"
    description: "Sum of Amount Spend"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format: "$###,###.00"
  }

  measure: amound_spend_usd_mtd {
    label: "$ Cost MtD"
    description: "Sum of Amount Spent - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format: "$###,###.00"
    filters: [mtd_flag: "yes"]
  }

  measure: amound_spend_usd_acq {
    label: "$ Cost Acq"
    description: "Sum of Amount Spend of Acq camps"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format: "$###,###.00"
    filters: [acq_camp_flag: "yes"]
  }

  measure: amound_spend_usd_acq_mtd {
    label: "$ Cost Acq MtD"
    description: "Sum of Amount Spend of Acq camps - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format: "$###,###.00"
    filters: [acq_camp_flag: "yes", mtd_flag: "yes"]
  }

  measure: downloads {
    label: "# Downloads"
    description: "Sum of Downloads"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_DOWNLOADS" ;;
  }

  measure: downloads_mtd {
    label: "# Downloads MtD"
    description: "Sum of Downloads - Month to Date"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_DOWNLOADS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: num_platform_engagements {
    label: "# Platform Engagements"
    description: "Number of engagements with our ads on ad platform pages"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_ENGAGEMENTS" ;;
  }

  measure: num_platform_engagements_mtd {
    label: "# Platform Engagements MtD"
    description: "Number of engagements with our ads on ad platform pages - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_ENGAGEMENTS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: num_platform_form_submissions {
    label: "# Platform Form Submissions"
    description: "Number of times a user submitted a Deel owned form on an ad platform"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_FORM_SUBMISSIONS" ;;
  }

  measure: num_platform_form_submissions_mtd {
    label: "# Platform Form Submissions MtD"
    description: "Number of times a user submitted a Deel owned form on an ad platform - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_FORM_SUBMISSIONS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: num_platform_video_views {
    label: "# Platform Video Views"
    description: "Number of times a video is viewed"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS" ;;
  }

  measure: num_platform_video_views_mtd {
    label: "# Platform Video Views MtD"
    description: "Number of times a video is viewed - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: num_platform_video_views_75 {
    label: "# Platform 75% Video Views"
    description: "Number of times a video is 75% viewed"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS_75" ;;
  }

  measure: num_platform_video_views_75_mtd {
    label: "# Platform 75% Video Views MtD"
    description: "Number of times a video is 75% viewed - Month to Date"
    group_label: "Platform Metrics"
    type: sum
    sql: ${TABLE}."NUM_PLATFORM_VIDEO_VIEWS_75" ;;
    filters: [mtd_flag: "yes"]
  }

  measure: num_prospects {
    label: "# Prospect"
    description: "Count of Prospect created"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_PROSPECTS" ;;
    value_format_name: decimal_1
  }

  measure: num_prospects_mtd {
    label: "# Prospect MtD"
    description: "Count of Prospect created - Month to Date"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_PROSPECTS" ;;
    value_format_name: decimal_1
    filters: [mtd_flag: "yes"]
  }

  measure: num_marketing_qualified {
    label: "# MQL"
    description: "Count of Marketing Qualified Leads"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_MARKETING_QUALIFIED" ;;
    value_format_name: decimal_1
  }

  measure: num_marketing_qualified_mtd {
    label: "# MQL MtD"
    description: "Count of Marketing Qualified Leads - Month to Date"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_MARKETING_QUALIFIED" ;;
    value_format_name: decimal_1
    filters: [mtd_flag: "yes"]
  }

  measure: num_demo_occurred {
    label: "# Demo Occurred"
    description: "Count of Demos Occurred"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_DEMO_OCCURRED" ;;
    value_format_name: decimal_1
  }

  measure: num_demo_occurred_mtd {
    label: "# Demo Occurred MtD"
    description: "Count of Demos Occurred - Month to Date"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_DEMO_OCCURRED" ;;
    value_format_name: decimal_1
    filters: [mtd_flag: "yes"]
  }

  measure: num_sales_working {
    label: "# SWL"
    description: "Count of Sales Working Leads"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_SALES_WORKING" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_working_mtd {
    label: "# SWL MtD"
    description: "Count of Sales Working Leads - Month to Date"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_SALES_WORKING" ;;
    value_format_name: decimal_1
    filters: [mtd_flag: "yes"]
  }

  measure: num_sales_qualified {
    label: "# SQO"
    description: "Count of Sales Qualified Opportunities"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_SALES_QUALIFIED" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified_mtd {
    label: "# SQO MtD"
    description: "Count of Sales Qualified Opportunities - Month to Date"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_SALES_QUALIFIED" ;;
    value_format_name: decimal_1
    filters: [mtd_flag: "yes"]
  }

  measure: num_closed_won {
    label: "# Closed Won"
    description: "Count of Closed Won Opportunities"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_CLOSED_WON" ;;
    value_format_name: decimal_1
  }

  measure: num_closed_won_mtd {
    label: "# Closed Won MtD"
    description: "Count of Closed Won Opportunities - Month to Date"
    group_label: "Attribution Metrics"
    type: sum
    sql: ${TABLE}."NUM_CLOSED_WON" ;;
    value_format_name: decimal_1
    filters: [mtd_flag: "yes"]
  }

  measure: pipeline_arr_generated {
    label: "$ Pipeline ARR Generated"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - All opportunities except Pre-qual"
    group_label: "Revenues"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_GENERATED" ;;
    value_format_name: usd_0
  }

  measure: pipeline_arr_open {
    label: "$ Pipeline ARR Open"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Open opportunities(not Closed or Pre-qual)"
    group_label: "Revenues"
    type: sum
    sql:${TABLE}."PIPELINE_ARR_OPEN";;
    value_format_name: usd_0
  }

  measure: closed_won_arr_forecast {
    label: "$ Forecasted Closed Won ARR"
    description: "Forecasted revenue based on estimates by Deel's Sales team at opportunity creation (sum of unit prices of opportunity line items) - Only Closed Won opportunities"
    group_label: "Revenues"
    type: sum
    sql:${TABLE}."CLOSED_WON_ARR_FORECAST" ;;
    value_format_name: usd_0
  }

  measure: estimated_sqo_arr_forecast {
    label: "$ Estimated ARR Forecast"
    description: "An estimate for Closed Won ARR Forecast, based on historic values for conversion from SQO to Closed Won"
    group_label: "Revenues"
    type: sum
    sql: ${TABLE}."ESTIMATED_SQO_ARR_FORECAST" ;;
    value_format_name: usd_0
  }

  ######################
  #--DYNAMIC MEASURES--#
  ######################

  measure: d_clicks {
    label: "# D Clicks"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of clicks. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${clicks_mtd}
      {% else %}
        ${clicks}
      {% endif %};;
  }

  measure: d_impressions {
    label: "# D Impressions"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of impressions. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${impressions_mtd}
      {% else %}
        ${impressions}
      {% endif %};;
  }

  measure: d_amount_spend_usd {
    label: "$ D Cost"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of amount spent. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${amound_spend_usd_mtd}
      {% else %}
        ${amound_spend_usd}
      {% endif %};;
    value_format: "$###,###.00"
  }

  measure: d_amount_spend_usd_acq {
    label: "$ D Cost Acq"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of amount spent of Acquisition campaigns. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${amound_spend_usd_acq_mtd}
      {% else %}
        ${amound_spend_usd_acq}
      {% endif %};;
    value_format: "$###,###.00"
  }

  measure: d_platform_engagements {
    label: "# D Platform Engagements"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of platform engagements. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_engagements_mtd}
      {% else %}
        ${num_platform_engagements}
      {% endif %};;
  }

  measure: d_platform_form_submissions {
    label: "# D Platform Form Submissions"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of platform form submissions. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_form_submissions_mtd}
      {% else %}
        ${num_platform_form_submissions}
      {% endif %};;
  }

  measure: d_platform_video_views {
    label: "# D Platform Video Views"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of platform video views. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_video_views_mtd}
      {% else %}
        ${num_platform_video_views}
      {% endif %};;
  }

  measure: d_platform_video_views_75 {
    label: "# D Platform 75% Video Views"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic sum of platform 75% video views. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_platform_video_views_75_mtd}
      {% else %}
        ${num_platform_video_views_75}
      {% endif %};;
  }

  measure: d_downloads {
    label: "# D Download"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of download. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${downloads_mtd}
      {% else %}
        ${downloads}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_prospects {
    label: "# D Prospect"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of prospect created. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_prospects_mtd}
      {% else %}
        ${num_prospects}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_marketing_qualified {
    label: "# D MQL"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of marketing qualified leads. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_marketing_qualified_mtd}
      {% else %}
        ${num_marketing_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_demo_occurred {
    label: "# D Demo Occurred"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of demos Occurred. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_demo_occurred_mtd}
      {% else %}
        ${num_demo_occurred}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_sales_working {
    label: "# D SWL"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of sales working leads. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_working_mtd}
      {% else %}
        ${num_sales_working}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_sales_qualified {
    label: "# D SQO"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of sales qualified opportunities. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_sales_qualified_mtd}
      {% else %}
        ${num_sales_qualified}
      {% endif %};;
    value_format_name: decimal_1
  }

  measure: d_num_closed_won {
    label: "# D Closed Won"
    type: number
    group_label: "Dynamic Measures"
    description: "Dynamic count of closed won opportunities. This measure is updated by Period Component parameter."
    label_from_parameter: metric_aggregation_level
    sql:
      {% if metric_aggregation_level._parameter_value == 'MTD' %}
        ${num_closed_won_mtd}
      {% else %}
        ${num_closed_won}
      {% endif %};;
    value_format_name: decimal_1
  }

  #####################
  #--COST PER METRIC--#
  #####################

  measure: CPC {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_clicks},0) ;;
    value_format: "$###,###.00"
  }

  measure: CPM {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF((${d_impressions}/1000),0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_platform_engagement {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_engagements},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_platform_form_submission {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_form_submissions},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_platform_video_view {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_video_views},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_platform_video_view_75 {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_platform_video_views_75},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_download {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_downloads},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_prospect {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_prospects},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_mql {
    label: "Cost per MQL"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_marketing_qualified},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_demo_occurred {
    label: "Cost per Demo Occurred"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_demo_occurred},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_swl {
    label: "Cost per SWL"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_sales_working},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_sqo {
    label: "Cost per SQO"
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_sales_qualified},0) ;;
    value_format: "$###,###.00"
  }

  measure: cost_per_closed_won {
    type:  number
    group_label: "Cost per Metric"
    sql: ${d_amount_spend_usd}/NULLIF(${d_num_closed_won},0) ;;
    value_format: "$###,###.00"
  }

  ############
  #--RATIOS--#
  ############

  measure: CTR {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_clicks}/NULLIF(${d_impressions},0) ;;
  }

  measure: engagement_rate {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_platform_engagements}/NULLIF(${d_impressions},0) ;;
  }

  measure: video_view_rate {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_platform_video_views}/NULLIF(${d_impressions},0) ;;
  }
  measure: 75_video_view_rate {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${d_platform_video_views_75}/NULLIF(${d_impressions},0) ;;
  }

  measure: click_to_prospect {
    label: "% Click to Prospects Created"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_prospects} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_mql {
    label: "% Click to MQL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_marketing_qualified} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_demo_occurred {
    label: "% Click to Demo Occurred"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_occurred} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_swl {
    label: "% Click to SWL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_working} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_sqo {
    label: "% Click to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_closed_won {
    label: "% Click to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: prospect_created_to_mql {
    label: "% Prospects Created to MQL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_marketing_qualified} / nullif(${d_num_prospects}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_swl {
    label: "% MQL to SWL"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_working} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_demo_occurred {
    label: "% MQL to Demo Occurred"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_demo_occurred} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: sqo_to_closed_won {
    label: "% SQO to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_sales_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_sqo {
    label: "% MQL to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_occurred_to_sqo {
    label: "% Demo Occurred to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_demo_occurred}, 0) ;;
    value_format_name: percent_2
  }

  measure: swl_to_sqo {
    label: "% SWL to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_sales_qualified} / nullif(${d_num_sales_working}, 0) ;;
    value_format_name: percent_2
  }

  measure: mql_to_closed_won {
    label: "% MQL to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_marketing_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_occurred_to_closed_won {
    label: "% Demo Occurred to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${d_num_closed_won} / nullif(${d_num_demo_occurred}, 0) ;;
    value_format_name: percent_2
  }
}

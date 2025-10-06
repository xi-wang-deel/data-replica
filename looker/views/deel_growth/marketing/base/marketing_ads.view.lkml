view: marketing_ads {
  sql_table_name:
  -- if dev -- dev_analytics.marketing.marketing_ads
  -- if prod -- analytics.marketing.marketing_ads
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:NILAY TURMEN ;;
## Created date:17/12/2024;;
## Updated date:17/12/2024;;
## Description:'Dim table providing detailed information about ads, including attributes such as category, type, language, and other metadata, enabling consistent enrichment.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key of ad, campaign, source and marketing program. The unique identifier of our ads."
  }

  dimension: campaign_id {
    type: number
    sql: ${TABLE}.campaign_id ;;
    description: "The identifier of the campaign associated with the ad"
  }

  dimension: marketing_program {
    type: string
    hidden: yes
    sql: ${TABLE}.marketing_program ;;
    description: "The program the marketing campaign associated with the ad belongs to"
  }

  dimension: marketing_team {
    type: string
    hidden: yes
    sql: ${TABLE}.marketing_team ;;
    description: "The team owning the budget for the campaign, e.g., Paid"
  }

  dimension: utm_source {
    type: string
    hidden: yes
    sql: ${TABLE}.utm_source ;;
    description: "UTM Source sent for the campaign associated with the ad"
  }

  dimension: campaign_name {
    type: string
    sql: ${TABLE}.campaign_name ;;
    description: "The name fo the campaign associated with the ad"
  }

  dimension: campaign_join_key {
    type: string
    hidden: yes
    sql: ${TABLE}.campaign_join_key ;;
    description: "The field used to join different traffic sources. This will match the entity sent as utm_campaign
    for each networks, either the name or ID of the campaign"
  }

  dimension: consider_content_type {
    type: string
    sql: ${TABLE}.consider_content_type ;;
    description: "Mapping of consideration stage ads to further types"
  }

  dimension: ad_name {
    type: string
    sql: ${TABLE}.ad_name ;;
    description: "The name of the ads used to identify and join. This corresponds to the entity sent as `utm_content` across networks"
  }

  dimension: ad_stage {
    type: string
    sql: ${TABLE}.ad_stage ;;
    description: "The stage of the ads lifecycle e.g., awareness, consideration etc."
  }

  dimension: ad_category {
    type: string
    sql: ${TABLE}.ad_category ;;
    description: "The category of ad extracted from the ad name, provides info about the product"
  }

  dimension: ad_type {
    type: string
    sql: ${TABLE}.ad_type ;;
    description: "The type/format of the ad e.g., video, display, podcast etc."
  }

  dimension: ad_details {
    type: string
    sql: ${TABLE}.ad_details ;;
    description: "Additional descriptive details about the ad that assist in identifying. It contains creative name and other details of the ad"
  }

  dimension: ad_language {
    type: string
    sql: ${TABLE}.ad_language ;;
    description: "The language of the ads content"
  }

  dimension: ad_creative_name {
    type: string
    sql: ${TABLE}.ad_creative_name ;;
    description: "The specific creative asset name or identifier for the ad"
  }

  dimension: ad_other_details {
    type: string
    sql: ${TABLE}.ad_other_details ;;
    description: "Other relevant metadata or details about the ad"
  }

  dimension: ad_other_details2 {
    type: string
    sql: ${TABLE}.ad_other_details2 ;;
    description: "Supplementary metadata or secondary details related to the ad"
  }

  dimension: ad_primary_product_code {
    type: string
    sql: ${TABLE}.ad_primary_product_code ;;
    description: "Mapping of ad category to deel primary product codes"
  }

  dimension_group: ad_created {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.created_at ;;
  }

  dimension_group: ad_last_seen {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.last_seen_at ;;
  }

#}

}

view: marketing_campaigns {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.marketing_campaigns
    -- if prod -- analytics.marketing.marketing_campaigns
    ;;

  dimension: campaign_ad_type {
    type: string
    sql: ${TABLE}."AD_TYPE" ;;
  }

  dimension: campaign_audience {
    type: string
    sql: ${TABLE}."AUDIENCE" ;;
  }

  dimension: campaign_category {
    type: string
    sql: ${TABLE}."CAMPAIGN_CATEGORY" ;;
  }

  dimension: campaign_details {
    type: string
    sql: ${TABLE}."CAMPAIGN_DETAILS" ;;
  }

  dimension: campaign_group {
    type: string
    sql: ${TABLE}."CAMPAIGN_GROUP" ;;
  }

  dimension: campaign_id {
    type: number
    sql: ${TABLE}."CAMPAIGN_ID" ;;
  }

  dimension: campaign_name {
    type: string
    sql: ${TABLE}."CAMPAIGN_NAME" ;;
  }

  dimension: campaign_join_key {
    hidden: yes
    type: string
    sql: ${TABLE}."CAMPAIGN_JOIN_KEY" ;;
  }

  dimension: campaign_type {
    type: string
    sql: ${TABLE}."CAMPAIGN_TYPE" ;;
  }

  dimension: campaign_company_size {
    type: string
    sql: ${TABLE}."COMPANY_SIZE" ;;
  }

  dimension: campaign_country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: created_at {
    type: string
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: geo_info {
    type: string
    sql: ${TABLE}."GEO_INFO" ;;
  }

  dimension: campaign_other_details {
    type: string
    sql: ${TABLE}."OTHER_DETAILS" ;;
  }

  dimension: campaign_region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: campaign_targeting {
    type: string
    sql: ${TABLE}."TARGETING" ;;
  }

  dimension: campaign_tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  dimension: utm_medium {
    type: string
    hidden: yes
    sql: ${TABLE}."UTM_MEDIUM" ;;
  }

  dimension: utm_source {
    type: string
    hidden: yes
    sql: ${TABLE}."UTM_SOURCE" ;;
  }

  dimension: campaign_vendor {
    type: string
    sql: ${TABLE}."VENDOR" ;;
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}.deel_region ;;
    description: "Grouping of campaign region to deel region definitions. For instance: NAM + LATAM = AMS"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "Grouping of campaign company size to deel company segments"
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Mapping of campaign category to deel business units"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Mapping of campaign category to deel primary product codes"
  }

  dimension: has_utm_content {
    type: yesno
    sql: ${TABLE}.has_utm_content ;;
  }

  dimension: is_searchbrand_type {
    type: yesno
    sql: ${TABLE}.is_searchbrand_type ;;
  }

  dimension: is_abm_campaign {
    group_label: "ABM Campaigns"
    type: yesno
    sql: ${TABLE}.is_abm_campaign ;;
  }

  dimension: abm_campaign_abm_program_type {
    group_label: "ABM Campaigns"
    label: "ABM Program"
    type: string
    sql: case when ${campaign_name} like any ('%^_ind-%') ESCAPE '^' then '1 to Many'
      when ${campaign_name} like '%-abm%' and ${campaign_name} like '%1to1%' then '1 to 1'
        when ${campaign_name} like '%-abm%' and ${campaign_name} not like '%1to1%' then '1 to Few'
      else 'No ABM Program' end;;

  }

  dimension: funnel_stage {
    type: string
    sql: ${TABLE}.funnel_stage ;;
  }

  dimension: marketing_program {
    type: string
    sql: ${TABLE}.marketing_program ;;
  }

  dimension: marketing_team {
    type: string
    sql: ${TABLE}.marketing_team ;;
  }

  dimension: campaign_name_product {
    label: "Campaign Name: Product"
    description: "Product category extracted from the campaign-name."
    hidden: no
    type: string
    sql: case when lower(replace(${campaign_name},'_','-')) like any ('%gmobil%','%mobility%') then 'MOB'
          when lower(replace(${campaign_name},'_','-')) like any ('%ghic%','%contractor%','%-ic-%','%ic-rtgall%') then 'IC / COR'
            when lower(replace(${campaign_name},'_','-')) like any ('%gheor%','%eor%','%countryhire%')  then 'EOR'
              when lower(replace(${campaign_name},'_','-')) like any ('%-hr-%','%hris%','%hrms%','%deelhr%','%hcm%','%hr-rtgall%')  then 'DHR'
                when lower(replace(${campaign_name},'_','-')) like any ('%-peo-%','%usp%','%ghpeo%','%peo-%','%benefitsadmin%') then 'PEO / USP'
              when lower(replace(${campaign_name},'_','-')) like any ('%-gp-%','%payroll%','%gp-rtgall%') then 'GP'
            when lower(replace(${campaign_name},'_','-')) like any ('%-it-%','%deelit%','%hofy%','%equipment%') then 'IT'
          else 'General / Other'
        end;;
  }

  dimension: flag_evergreen_campaigns {
    group_label: "Flags"
    label: "Flag: Is Evergreen Campaign"
    type: string
    sql: case when ${marketing_program} = 'abm' then 'no'
            when ${campaign_group} = 'decision' then 'no'
              when ${campaign_group} = 'community' then 'no'
            when ${marketing_program} = 'cycle' then 'no'
          else 'yes'
        end;;
  }

  dimension: marketing_program_and_source {
    hidden: yes
    type: string
    sql: concat(${marketing_program}, ' / ',coalesce(${utm_source}, '-1')) ;;
  }

  dimension_group: campaign_created {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: campaign_last_seen {
    type: time
    timeframes: [date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_SEEN_AT" ;;
  }

  measure: count {
    type: count
    drill_fields: [campaign_name]
  }
}

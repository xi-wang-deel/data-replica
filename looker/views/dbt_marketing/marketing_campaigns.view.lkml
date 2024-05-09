view: marketing_campaigns {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.marketing_campaigns
    -- if prod -- analytics.dbt_marketing.marketing_campaigns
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

  dimension: campaign_name_product {
    label: "Campaign Name: Product"
    hidden: no
    type: string
    sql: case when lower(${campaign_name}) like any ('%gmobil%','%mobility%') escape '_' then 'mobility'
          when lower(${campaign_name}) like any ('%ghic%','%contractor%','%\_ic_\%','%ic-rtgall%') escape '_' then 'ic'
            when lower(${campaign_name}) like any ('%gheor%','%eor%','%countryhire%') escape '_' then 'eor'
              when lower(${campaign_name}) like any ('%\_hr-\%','%\_hr_\%','%hris%','%hrms%','%deelhr%','%hcm%','%hr-rtgall%') escape '_' then 'hris'
                when lower(${campaign_name}) like any ('%\_peo_\%','%usp%','%ghpeo%','%peo-%','%benefitsadmin%') escape '_' then 'peo / usp'
              when lower(${campaign_name}) like any ('%compliance%','%legal%','%\_lc_\%','%lc-rtgall%') escape '_' then 'compliance'
            when lower(${campaign_name}) like any ('%\_gp_\%','%payroll%','%gp-rtgall%') escape '_' then 'gp'
          else 'general' end;;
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

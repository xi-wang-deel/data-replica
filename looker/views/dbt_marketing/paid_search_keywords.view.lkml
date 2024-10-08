view: paid_search_keywords {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.paid_search_keywords
    -- if prod -- analytics.marketing.paid_search_keywords
    ;;

  dimension_group: traffic {
    type: time
    group_label: "Date: Traffic"
    timeframes: [raw,date,week,month,quarter,year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TRAFFIC_DATE" ;;
  }


  dimension: keyword {
    type: string
    sql: ${TABLE}."KEYWORD" ;;
  }

  dimension: utm_medium {
    group_label: "Campaign Identifies | UTM Params"
    type: string
    sql: ${TABLE}."UTM_MEDIUM" ;;
  }

  dimension: utm_source {
    group_label: "Campaign Identifies | UTM Params"
    type: string
    sql: ${TABLE}."UTM_SOURCE" ;;
  }

  dimension: campaign_id {
    group_label: "Campaign Identifies | UTM Params"
    type: string
    sql: ${TABLE}."CAMPAIGN_ID" ;;
  }

  dimension: business_unit {
    group_label: "Product Category | Business Unit"
    description: "The business unit associated with each primary product code / product category. This mapping occurs in the dwh."
    type: string
    sql: ${TABLE}."BUSINESS_UNIT" ;;
  }

  dimension: primary_product_code {
    group_label: "Product Category | Business Unit"
    description: "The primary product code (product category), attached to each keyword through our mapping table in the dwh. New Keywords are 'unmapped'."
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
  }

  dimension: product_category {
    group_label: "Product Category | Business Unit"
    description: "Grouping of primary product codes, using paid marketing definitions."
    type: string
    sql: case when ${primary_product_code} = 'gp' then 'GP'
          when ${primary_product_code} in ('ic','shd') then 'IC / SHD'
            when ${primary_product_code} = 'eor' then 'EOR'
              when ${primary_product_code} = 'mob' then 'MOB'
                when ${primary_product_code} in ('peo','usp') then 'PEO / USP'
                when ${primary_product_code} = 'dhr' then 'DHR'
              when ${primary_product_code} = 'it' then 'IT'
            else 'General / Other'
          end;;
  }

  dimension: is_keyword_product_category_unmapped {
    type: yesno
    group_label: "Product Category | Business Unit"
    label: "Flag: Keyword Product Category Unmapped"
    description: "This flag (Yes / No) allows us to identify all new keywords, which haven't been mapped to a product category yet."
    sql: case when ${primary_product_code} is null then True else False end ;;
  }

  dimension: suggested_product_category {
    hidden: yes
    description: "Product category extracted from keyword."
    type: string
    sql: case when lower(${keyword}) like any ('%eor%','%employer of record%','%global hiring%','%employee of record%', '%global hiring%','%hiring in%', '%hire%', '%hiring%') then 'EOR'
        when lower(${keyword}) like any ('%contractor%', '%contingent%','%shield%','%freelancer%','%1099%','%contratistas%') then 'IC / SHD'
          when lower(${keyword}) like any ('%payroll%','%pay%','%nomina%','%paie%','%portage salarial%','%pagos,paga%') then 'GP'
              when lower(${keyword}) like any ('%mobility%','%immigration%','%visa%','%relocate%','%relocation%','%sponsor%','%immigratie%','%legalpad%') then 'MOB'
            when lower(${keyword}) like any ('%peo%','%professional employer organization%','%professional employee organization%','%us payroll%','%domestic payroll%','%usa payroll%','%employee leasing%','%benefit%','%domestic payroll%','%local payroll%','%insurance%','%healthcare%','%401k%')  then 'PEO / USP'
        when lower(${keyword}) like any ('%deel hr%','%deal hr%','%hris%','%hrms%','%hrit%','%hcm%','%engage%','%onboarding%','%survey%','%pto%','%rh%','%free%','%performance%','%lms%','%zavvy%','%time off%') then 'DHR'
      else 'General / Other' end;;
  }

  dimension: combo_region_tier {
    label: "Region Tier Combo"
    description: "This combo dimension uses prospect region tier for cost by country breakdown provided paid channels and it uses campaign region tier for others."
    type: string
    sql: case
          when ${marketing_campaigns.campaign_region} = 'ww' then upper(${marketing_campaigns.campaign_region})
          when ${marketing_campaigns.campaign_region} = 'nam' and ${marketing_campaigns.campaign_tier} = 't1' then 'AMS-T1'
          when ${marketing_campaigns.campaign_region} = 'nam' and ${marketing_campaigns.campaign_tier} = 't2' then 'AMS-T3'
          when ${marketing_campaigns.campaign_region} = 'emea' and ${marketing_campaigns.campaign_tier} = 't1a' then 'EMEA-T1'
          when ${marketing_campaigns.campaign_region} = 'emea' and ${marketing_campaigns.campaign_tier} = 't1b' then 'EMEA-T1'
          when ${marketing_campaigns.campaign_region} = 'latam' and ${marketing_campaigns.campaign_tier} = 't1' then 'BRAZIL-T1'
          when ${marketing_campaigns.campaign_region} = 'latam' and ${marketing_campaigns.campaign_tier} = 't2' then 'AMS-T2'
          else upper(concat(${marketing_campaigns.campaign_region}, '-', ${marketing_campaigns.campaign_tier}))
        end ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: impressions {
    description: "Impressions per keyword"
    type: sum
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
    drill_fields: []
  }

  measure: clicks {
    description: "Clicks per keyword"
    type: sum
    sql: ${TABLE}."NUM_CLICKS" ;;
    drill_fields: []
  }

  measure: cost {
    description: "Total cost [$]"
    label: "Cost [$]"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format_name: usd_0
  }

  measure: ctr {
    description: "Clicks / Impressions"
    label: "CTR [%]"
    type: number
    sql: ${clicks} / nullif(${impressions},0);;
    value_format_name: percent_1
  }

  measure: cpc {
    description: "Cost [$] / Clicks"
    label: "CPC [€]"
    type: number
    sql: ${cost} / nullif(${clicks},0);;
    value_format_name: usd
  }

  measure: cpm {
    description: "Cost [$] per thousand impressions"
    label: "CPM [€]"
    type: number
    sql: (${cost} / nullif(${impressions},0)*1000);;
    value_format_name: usd
  }

}

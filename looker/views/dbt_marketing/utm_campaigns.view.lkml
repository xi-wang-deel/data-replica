view: utm_campaigns {
  sql_table_name: "DBT_MARKETING"."UTM_CAMPAIGNS"
    ;;

  dimension: surrogate_campaign_id {
    type: string
    sql: ${TABLE}."SURROGATE_CAMPAIGN_ID" ;;
  }

  dimension: utm_campaign {
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: utm_content {
    type: string
    sql: ${TABLE}."UTM_CONTENT" ;;
  }

  dimension: utm_medium {
    type: string
    sql: ${TABLE}."UTM_MEDIUM" ;;
  }

  dimension: utm_source {
    type: string
    sql: ${TABLE}."UTM_SOURCE" ;;
  }

  dimension: utm_term {
    type: string
    sql: ${TABLE}."UTM_TERM" ;;
  }

  dimension: utm_medium_group {
    type: string
    sql:case when ${TABLE}."UTM_MEDIUM" = 'article' then 'article'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' then 'free-company-profile'
        when ${TABLE}."UTM_MEDIUM" = 'contributed-content' then 'contributed-content'
        when ${TABLE}."UTM_MEDIUM" = 'display' then 'display'
        when ${TABLE}."UTM_MEDIUM" = 'email-sequence' then 'email sequence'
        when ${TABLE}."UTM_MEDIUM" = 'email' then 'email'
        when ${TABLE}."UTM_MEDIUM" = 'intent-data' then 'intent-data'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' then 'native-ads'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' then 'organic-social'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' then 'paid-company-listing'
        when ${TABLE}."UTM_MEDIUM" = 'paid-content-syndication' then 'paid-content-syndication'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' then 'paid-listicle'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' then 'paid-search'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' then 'paid-social'
        when ${TABLE}."UTM_MEDIUM" = 'paid-video' then 'paid-video'
        when ${TABLE}."UTM_MEDIUM" = 'pdf' then 'pdf'
        when ${TABLE}."UTM_MEDIUM" = 'podcast' then 'podcast'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' then 'sponsored-newsletter'
        when ${TABLE}."UTM_MEDIUM" = 'webinar' then 'webinar'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow' then 'tradeshow'
        when ${TABLE}."UTM_MEDIUM" = 'event' then 'event'
        when ${TABLE}."UTM_MEDIUM" = 'partner' then 'partner'
        when ${TABLE}."UTM_MEDIUM" is null then 'not-stamped'
        else 'wrongly-stamped' end;;
  }

  dimension: utm_medium_source_group {
    type: string
    sql: case when ${TABLE}."UTM_MEDIUM" = 'article' and ${TABLE}."UTM_SOURCE" = 'quora' then 'article / quora'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'capterra' then 'free-company-profile / capterra'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'g2' then 'free-company-profile / g2'
        when ${TABLE}."UTM_MEDIUM" = 'free-company-profile' and ${TABLE}."UTM_SOURCE" = 'trustpilot' then 'free-company-profile / trustpilot'
        when ${TABLE}."UTM_MEDIUM" = 'contributed-content' and ${TABLE}."UTM_SOURCE" = 'hubspot.com' then 'contributed-content / hubspot.com'
        when ${TABLE}."UTM_MEDIUM" = 'display' and ${TABLE}."UTM_SOURCE" = 'google' then 'display / google'
        when ${TABLE}."UTM_MEDIUM" = 'display' and ${TABLE}."UTM_SOURCE" = 'thetradedesk' then 'display / thetradedesk'
        when ${TABLE}."UTM_MEDIUM" = 'email-sequence' and ${TABLE}."UTM_SOURCE" = 'outreach' then 'email-sequence / outreach'
        when ${TABLE}."UTM_MEDIUM" = 'email' and ${TABLE}."UTM_SOURCE" = 'hs_automation' then 'email / hs_automation'
        when ${TABLE}."UTM_MEDIUM" = 'email' and ${TABLE}."UTM_SOURCE" = 'hs_email' then 'email / hs_email'
        when ${TABLE}."UTM_MEDIUM" = 'email' and ${TABLE}."UTM_SOURCE" = 'sendgrid' then 'email / sendgrid'
        when ${TABLE}."UTM_MEDIUM" = 'intent-data' and ${TABLE}."UTM_SOURCE" = 'g2' then 'intent-data / g2'
        when ${TABLE}."UTM_MEDIUM" = 'intent-data' and ${TABLE}."UTM_SOURCE" = 'clearbit' then 'intent-data / clearbit'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' and ${TABLE}."UTM_SOURCE" = 'outbrain' then 'native-ads / outbrain'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' and ${TABLE}."UTM_SOURCE" = 'taboola' then 'native-ads / taboola'
        when ${TABLE}."UTM_MEDIUM" = 'native-ads' and ${TABLE}."UTM_SOURCE" = 'yahoo-ads' then 'native-ads / yahoo-ads'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'facebook' then 'organic-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'instagram' then 'organic-social / instagram'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'linkedin' then 'organic-social / linkedin'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'reddit' then 'organic-social / reddit'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'tiktok' then 'organic-social / tiktok'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'twitter' then 'organic-social / twitter'
        when ${TABLE}."UTM_MEDIUM" = 'organic-social' and ${TABLE}."UTM_SOURCE" = 'youtube' then 'organic-social / youtube'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'capterra' then 'paid-company-listing / capterra'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'g2' then 'paid-company-listing / g2'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'sourceforge' then 'paid-company-listing / sourceforge'
        when ${TABLE}."UTM_MEDIUM" = 'paid-company-listing' and ${TABLE}."UTM_SOURCE" = 'trustpilot' then 'paid-company-listing / trustpilot'
        when ${TABLE}."UTM_MEDIUM" = 'paid-content-syndication' and ${TABLE}."UTM_SOURCE" = 'madison-logic' then 'paid-content-syndication / madison-logic'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'natural-intelligence' then 'paid-listicle / natural-intelligence'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'matchr' then 'paid-listicle / matchr'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'mvf-global' then 'paid-listicle / mvf-global'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'natural_intelligence' then 'paid-listicle / natural_intelligence'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'peoplemanagingpeople' then 'paid-listicle / peoplemanagingpeople'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'selectsoftwarereviews' then 'paid-listicle / selectsoftwarereviews'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'shortlister' then 'paid-listicle / shortlister'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'hrlineup' then 'paid-listicle / hrlineup'
        when ${TABLE}."UTM_MEDIUM" = 'paid-listicle' and ${TABLE}."UTM_SOURCE" = 'recruiterslineup' then 'paid-listicle / recruiterslineup'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' and ${TABLE}."UTM_SOURCE" = 'bing' then 'paid-search / bing'
        when ${TABLE}."UTM_MEDIUM" = 'paid-search' and ${TABLE}."UTM_SOURCE" = 'google' then 'paid-search / google'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'blind-ads' then 'paid-social / blind-ads'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'facebook' then 'paid-social / facebook'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'linkedin' then 'paid-social / linkedin'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'quora' then 'paid-social / quora'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'reddit' then 'paid-social / reddit'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'tiktok' then 'paid-social / tiktok'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'twitter' then 'paid-social / twitter'
        when ${TABLE}."UTM_MEDIUM" = 'paid-social' and ${TABLE}."UTM_SOURCE" = 'youtube' then 'paid-social / youtube'
        when ${TABLE}."UTM_MEDIUM" = 'paid-video' and ${TABLE}."UTM_SOURCE" = 'youtube' then 'paid-video / youtube'
        when ${TABLE}."UTM_MEDIUM" = 'pdf' and ${TABLE}."UTM_SOURCE" = 'gated_assets' then 'pdf / gated_assets'
        when ${TABLE}."UTM_MEDIUM" = 'podcast' and ${TABLE}."UTM_SOURCE" = '20vc' then 'podcast / 20vc'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'cfotrends' then 'sponsored-newsletter / cfotrends'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'cooupdate' then 'sponsored-newsletter / cooupdate'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'digitalworkplacetrends' then 'sponsored-newsletter / digitalworkplacetrends'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hitechedge' then 'sponsored-newsletter / hitechedge'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hr-morning' then 'sponsored-newsletter / hr-morning'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hrpronews' then 'sponsored-newsletter / hrpronews'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'inside.com' then 'sponsored-newsletter / inside.com'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'insideoffice' then 'sponsored-newsletter / insideoffice'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'owler' then 'sponsored-newsletter / owler'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'paved' then 'sponsored-newsletter / paved'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'personnel-today' then 'sponsored-newsletter / personnel-today'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'slidebean' then 'sponsored-newsletter / slidebean'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'smartbriefcfos' then 'sponsored-newsletter / smartbriefcfos'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'trendsvc' then 'sponsored-newsletter / trendsvc'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'hrbrew' then 'sponsored-newsletter / hrbrew'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'ceotrends' then 'sponsored-newsletter / ceotrends'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'enterprisewebpro' then 'sponsored-newsletter / enterprisewebpro'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'ere' then 'sponsored-newsletter / ere'
        when ${TABLE}."UTM_MEDIUM" = 'sponsored-newsletter' and ${TABLE}."UTM_SOURCE" = 'eemagazine' then 'sponsored-newsletter / eemagazine'
        when ${TABLE}."UTM_MEDIUM" = 'webinar' and ${TABLE}."UTM_SOURCE" = 'webinar' then 'webinar / webinar'
        when ${TABLE}."UTM_MEDIUM" = 'tradeshow' and ${TABLE}."UTM_SOURCE" = 'tradeshow' then 'tradeshow / tradeshow'
        when ${TABLE}."UTM_MEDIUM" = 'event' and ${TABLE}."UTM_SOURCE" = 'event' then 'event / event'
        when ${TABLE}."UTM_MEDIUM" = 'partner' and ${TABLE}."UTM_SOURCE" = 'partner' then 'partner / partner'
        when ${TABLE}."UTM_MEDIUM" is null and ${TABLE}."UTM_SOURCE" is null then 'not-stamped'
        else 'wrongly-stamped' end;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}

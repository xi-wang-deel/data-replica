view: search_keywords {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.search_keywords
    -- if prod -- analytics.dbt_marketing.search_keywords
    ;;

    dimension_group: date {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."DATE" ;;
    }

    dimension: country {
      type: string
      sql: ${TABLE}."COUNTRY" ;;
    }

    dimension: device {
      type: string
      sql: ${TABLE}."DEVICE" ;;
    }

    dimension: keyword {
      type: string
      sql: ${TABLE}."KEYWORD" ;;
    }

    dimension: keyword_group {
      type: string
      sql: ${TABLE}."KEYWORD_GROUP" ;;
    }

    dimension: page {
      type: string
      sql: ${TABLE}."PAGE" ;;
    }

    dimension: position {
      type: number
      sql: ${TABLE}."POSITION" ;;
      value_format_name: decimal_2
    }

  dimension: product_category {
    type: string
    sql: case when lower(${keyword}) like any ('%eor%','%employer of record%','%global hiring%','%employee of record%', '%global hiring%','%hiring in%', '%hire%', '%hiring%') then 'eor'
          when lower(${keyword}) like any ('%contractor%', '%contingent%','%shield%','%freelancer%','%1099%','%contratistas%') then 'ic'
            when lower(${keyword}) like any ('%payroll%','%pay%','%nomina%','%paie%','%portage salarial%','%pagos,paga%') then 'gp'
                when lower(${keyword}) like any ('%mobility%','%immigration%','%visa%','%relocate%','%relocation%','%sponsor%','%immigratie%','%legalpad%') then 'mobility'
              when lower(${keyword}) like any ('%peo%','%professional employer organization%','%professional employee organization%','%us payroll%','%domestic payroll%','%usa payroll%','%employee leasing%','%benefit%','%domestic payroll%','%local payroll%','%insurance%','%healthcare%','%401k%')  then 'peo / usp'
            when lower(${keyword}) like any ('%legal%','%compliance%','%misclassification%','%contract%','%background check%') then 'compliance'
          when lower(${keyword}) like any ('%deel hr%','%deal hr%','%hris%','%hrms%','%hrit%','%hcm%','%engage%','%onboarding%','%survey%','%pto%','%rh%','%free%','%performance%','%lms%','%zavvy%','%time off%') then 'hris'
        else 'general' end;;
  }

    ################
    #---MEASURES---#
    ################

    measure: impressions {
      description: "Organic search impressions"
      type: sum
      sql: ${TABLE}."IMPRESSIONS" ;;
      drill_fields: []
    }

    measure: clicks {
      description: "Organic search clicks"
      type: sum
      sql: ${TABLE}."CLICKS" ;;
      drill_fields: []
    }

  measure: google_cost {
    description: "Cost for clicks on Adwords ads"
    type: sum
    sql: ${TABLE}."GOOGLE_COST" ;;
    drill_fields: []
    value_format_name: usd
  }

  measure: bing_cost {
    description: "Cost for clicks on Bing ads"
    type: sum
    sql: ${TABLE}."BING_COST" ;;
    drill_fields: []
    value_format_name: usd
  }
  }

view: search_keywords {
  sql_table_name: "DBT_MARKETING"."SEARCH_KEYWORDS"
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

    dimension: d_impressions {
      type: number
      hidden:  yes
      sql: ${TABLE}."IMPRESSIONS" ;;
    }

    dimension: d_clicks {
      type: number
      hidden:  yes
      sql: ${TABLE}."CLICKS" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: impressions {
      type: sum
      sql: ${d_impressions} ;;
      drill_fields: []
    }

    measure: clicks {
      type: sum
      sql: ${d_clicks} ;;
      drill_fields: []
    }
  }
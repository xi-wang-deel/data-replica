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

    ################
    #---MEASURES---#
    ################

    measure: impressions {
      type: sum
      sql: ${TABLE}."IMPRESSIONS" ;;
      drill_fields: []
    }

    measure: clicks {
      type: sum
      sql: ${TABLE}."CLICKS" ;;
      drill_fields: []
    }
  }
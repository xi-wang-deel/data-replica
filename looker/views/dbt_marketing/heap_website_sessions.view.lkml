view: heap_website_sessions {
  sql_table_name: "DBT_MARKETING"."HEAP_WEBSITE_SESSIONS"
    ;;

    dimension_group: session_date {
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
      sql: ${TABLE}."SESSION_DATE" ;;
    }

    dimension: domain {
      type: string
      sql: ${TABLE}."DOMAIN" ;;
    }

    dimension: country {
      type: string
      sql: ${TABLE}."COUNTRY" ;;
    }

    dimension: destination_url {
      type: string
      sql: ${TABLE}."DESTINATION_URL" ;;
    }

    dimension: channel_group {
      type: string
      sql: ${TABLE}."CHANNEL_GROUP" ;;
    }

    dimension: channel {
      type: string
      sql: ${TABLE}."CHANNEL" ;;
    }

    dimension: source {
      type: string
      sql: ${TABLE}."SOURCE" ;;
    }

    dimension: medium {
      type: string
      sql: ${TABLE}."MEDIUM" ;;
    }

    dimension: campaign {
      type: string
      sql: ${TABLE}."CAMPAIGN" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: session {
      type: sum
      sql: ${TABLE}."SESSION" ;;
      drill_fields: []
    }

    measure: visitor {
      type: sum
      sql: ${TABLE}."VISITOR" ;;
      drill_fields: []
    }

    measure: unique_visitor {
      type: sum
      sql: ${TABLE}."UNIQUE_VISITOR" ;;
      drill_fields: []
    }
  }